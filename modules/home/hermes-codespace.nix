# Hermes Desktop over the native Codespaces SSH workflow.
{ pkgs, ... }:

let
  inherit (pkgs) writeShellApplication;
  codespaceName = "upgraded-enigma-jj7rgw5xq9qq3pw4";

  findHermesPids = ''
    find_hermes_pids() {
      local proc exe exe_name arg is_hermes
      for proc in /proc/[0-9]*; do
        [[ -r "$proc/cmdline" ]] || continue
        exe="$(readlink "$proc/exe" 2>/dev/null || true)"
        exe_name="''${exe##*/}"
        case "$exe_name" in
          electron|"electron (deleted)") ;;
          *) continue ;;
        esac
        is_hermes=0
        while IFS= read -r -d $'\0' arg; do
          case "$arg" in
            --type=*)
              is_hermes=0
              break
              ;;
            */hermes-desktop-*/share/hermes-desktop)
              is_hermes=1
              ;;
          esac
        done < "$proc/cmdline"
        if (( is_hermes )); then
          printf '%s\n' "''${proc##*/}"
        fi
      done
    }
  '';

  hermesUp = writeShellApplication {
    name = "hermes-up";
    runtimeInputs = with pkgs; [
      coreutils
      gh
      gnugrep
      openssh
    ];
    text = ''
      CODESPACE="${codespaceName}"
      ALIAS="cs.${codespaceName}.main"
      SSH_DIR="$HOME/.ssh"
      SSH_INCLUDE="$SSH_DIR/hermes-codespace"

      ${findHermesPids}

      echo "Checking GitHub CLI authentication..."
      scopes="$(gh auth status --hostname github.com --json hosts --jq '.hosts | to_entries[] | .value[] | select(.active == true) | .scopes' 2>/dev/null || true)"
      if [[ -z "$scopes" ]]; then
        echo "error: GitHub CLI is not authenticated for github.com." >&2
        echo "Run: gh auth login" >&2
        exit 1
      fi
      if ! grep -Eq '(^|,[[:space:]]*)codespace([[:space:]]*,|$)' <<< "$scopes"; then
        echo "error: GitHub CLI token is missing the 'codespace' scope." >&2
        echo "Run: gh auth refresh -h github.com -s codespace" >&2
        exit 1
      fi

      if ! command -v hermes-desktop >/dev/null 2>&1; then
        echo "error: hermes-desktop is not installed or not on PATH." >&2
        exit 1
      fi

      current_state="$(gh api "/user/codespaces/$CODESPACE" --jq '.state' 2>/dev/null || true)"
      case "$current_state" in
        Available|Starting|Queued|Provisioning|Awaiting|Updating|Rebuilding)
          echo "Codespace $CODESPACE is already $current_state; skipping start request."
          ;;
        *)
          echo "Starting Codespace $CODESPACE..."
          if ! gh api --method POST -H "Accept: application/vnd.github+json" "/user/codespaces/$CODESPACE/start" >/dev/null; then
            echo "error: failed to request Codespace start via GitHub API." >&2
            exit 1
          fi
          ;;
      esac

      echo "Waiting for Codespace to become available..."
      state=""
      ready=0
      deadline=$((SECONDS + 300))
      while (( SECONDS < deadline )); do
        state="$(gh api "/user/codespaces/$CODESPACE" --jq '.state' 2>/dev/null || true)"
        case "$state" in
          Available)
            ready=1
            break
            ;;
          Failed|Deleted|Unavailable|Moved|Archived)
            echo "error: Codespace entered terminal state: $state" >&2
            exit 1
            ;;
        esac
        sleep 5
      done
      if (( ! ready )); then
        echo "error: timed out after 300s waiting for Codespace to become available (last state: $state)." >&2
        exit 1
      fi

      echo "Waiting for Codespace SSH to respond..."
      ssh_ready=0
      ssh_deadline=$((SECONDS + 120))
      while (( SECONDS < ssh_deadline )); do
        if timeout 20 gh codespace ssh -c "$CODESPACE" -- true </dev/null >/dev/null 2>&1; then
          ssh_ready=1
          break
        fi
        sleep 5
      done
      if (( ! ssh_ready )); then
        echo "error: timed out waiting for SSH in Codespace $CODESPACE." >&2
        exit 1
      fi

      echo "Updating SSH config at $SSH_INCLUDE..."
      umask 077
      mkdir -p "$SSH_DIR"
      chmod 700 "$SSH_DIR"
      tmp=""
      cleanup() {
        if [[ -n "$tmp" && -f "$tmp" ]]; then
          unlink "$tmp" 2>/dev/null || true
        fi
      }
      trap cleanup EXIT
      tmp="$(mktemp "$SSH_DIR/.hermes-codespace.XXXXXX")"
      chmod 600 "$tmp"
      if ! gh codespace ssh --config -c "$CODESPACE" >"$tmp"; then
        echo "error: failed to generate SSH configuration for $CODESPACE." >&2
        exit 1
      fi
      if ! grep -Eq "^[[:space:]]*Host[[:space:]]+$ALIAS([[:space:]]|$)" "$tmp"; then
        echo "error: generated SSH configuration does not contain expected host alias $ALIAS." >&2
        exit 1
      fi
      chmod 600 "$tmp"
      mv -f -- "$tmp" "$SSH_INCLUDE"
      tmp=""
      trap - EXIT

      ssh_config="$(ssh -G "$ALIAS" 2>/dev/null || true)"
      if ! grep -qi '^proxycommand ' <<< "$ssh_config"; then
        echo "error: $SSH_INCLUDE is not included by ~/.ssh/config." >&2
        echo "Rebuild and switch the Home Manager configuration so ~/.ssh/config includes ~/.ssh/hermes-codespace." >&2
        exit 1
      fi

      echo "Verifying Hermes Gateway ticket support in the Codespace..."
      probe=""
      if ! probe="$(timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" 'hermes gateway tickets --probe --json' 2>&1)"; then
        echo "error: failed to query Hermes Gateway ticket support on $ALIAS." >&2
        printf '%s\n' "$probe" >&2
        exit 1
      fi
      if ! grep -Eq '"protocol"[[:space:]]*:[[:space:]]*1' <<< "$probe" || ! grep -q '"native-http"' <<< "$probe"; then
        echo "error: remote Hermes Gateway does not advertise the required ticket support." >&2
        printf '%s\n' "$probe" >&2
        exit 1
      fi

      if ! timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" 'pgrep -x tailscaled >/dev/null 2>&1'; then
        echo "Starting Tailscale daemon in Codespace $CODESPACE..."
        if ! timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" 'bash -lc "sudo nohup tailscaled --tun=userspace-networking >/dev/null 2>&1 </dev/null &"'; then
          echo "error: failed to start tailscaled in Codespace $CODESPACE." >&2
          exit 1
        fi
        tailscale_ready=0
        tailscale_deadline=$((SECONDS + 30))
        while (( SECONDS < tailscale_deadline )); do
          if timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" 'sudo tailscale status >/dev/null 2>&1'; then
            tailscale_ready=1
            break
          fi
          sleep 1
        done
        if (( ! tailscale_ready )); then
          echo "error: tailscaled did not become ready in Codespace $CODESPACE." >&2
          exit 1
        fi
      fi

      webapp_status="$(timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" 'hermes webapp --status' 2>/dev/null || true)"
      if grep -q 'The gateway is not running' <<< "$webapp_status"; then
        echo "Starting Hermes Webapp in Codespace $CODESPACE..."
        if ! timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" 'bash -lc "nohup hermes webapp --host 127.0.0.1 --port 9120 --no-open >/dev/null 2>&1 </dev/null &"'; then
          echo "error: failed to start Hermes Webapp in Codespace $CODESPACE." >&2
          exit 1
        fi
      fi

      echo "Configuring Tailscale Serve for port 9120..."
      if ! timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" 'sudo tailscale serve --bg 9120'; then
        echo "error: failed to configure Tailscale Serve in Codespace $CODESPACE." >&2
        exit 1
      fi

      pids="$(find_hermes_pids)"
      if [[ -n "$pids" ]]; then
        echo "Hermes Desktop is already running."
      else
        echo "Launching Hermes Desktop..."
        nohup hermes-desktop >/dev/null 2>&1 &
      fi

      echo
      echo "Codespace $CODESPACE is ready over SSH alias $ALIAS."
      echo "First-time Desktop setup: Settings -> Machines -> Saved connections -> Add connection -> SSH"
      echo "  Name: Hermes Codespace"
      echo "  SSH host: $ALIAS"
      echo "  Click Test, make the connection Primary, and save it."
    '';
  };

  requireGhAuth = ''
    echo "Checking GitHub CLI authentication..."
    scopes="$(gh auth status --hostname github.com --json hosts --jq '.hosts | to_entries[] | .value[] | select(.active == true) | .scopes' 2>/dev/null || true)"
    if [[ -z "$scopes" ]]; then
      echo "error: GitHub CLI is not authenticated for github.com." >&2
      echo "Run: gh auth login" >&2
      exit 1
    fi
    if ! grep -Eq '(^|,[[:space:]]*)codespace([[:space:]]*,|$)' <<< "$scopes"; then
      echo "error: GitHub CLI token is missing the 'codespace' scope." >&2
      echo "Run: gh auth refresh -h github.com -s codespace" >&2
      exit 1
    fi
  '';

  requireSshAlias = ''
    ssh_config="$(ssh -G "$ALIAS" 2>/dev/null || true)"
    if ! grep -qi '^proxycommand ' <<< "$ssh_config"; then
      echo "error: SSH alias $ALIAS is not configured through ~/.ssh/config Include ~/.ssh/hermes-codespace." >&2
      echo "Rebuild and switch the Home Manager configuration before running this command." >&2
      exit 1
    fi
  '';

  hermesBackup = writeShellApplication {
    name = "hermes-backup";
    runtimeInputs = with pkgs; [
      age
      coreutils
      findutils
      gh
      gnugrep
      openssh
      unzip
      util-linux
    ];
    text = ''
      CODESPACE="${codespaceName}"
      ALIAS="cs.${codespaceName}.main"
      AGE_RECIPIENT="age1pq1s5zydyqqprjh26475qkq5hr8clqvxe64trqxqwu0wz6qpvgs4szk7pvj0938z4tjjw38nu2fesn68ts5pla55zuf89n2h9wwy9zt32dmqn59gvq9szsm5geytsyyqguc0tlgztkrwxrng5fz2d9866c6st06wkcl3x7r0wpehx6p2et2h76serewjsd3kfq6vvym354j5t72z2g67my07s3t2eq95j5ff69uvnmyzsrlpmpq9j9qwl3ywjrqqh8vqegrayxx6eaq2ggv2uqcycm0sjqntqdn4qfc6yskc3s7sa6ddfn7mut7p6emee5kjl3dztcc3q96nr9x24j847hnpmvxfgfuky6ffn97sk6net48h4lxt339qe38l25dpl36wqm44r7fy5huwprqzuvednpf8jz88vy8cgmfpycprqq0yp9vru62wl69s30a7s4p9ac42kdqleyvemr6hvpkfpf9r6z7yjkrnfhuydcn8s6x7klm4v9vah5f4mmcr6j6vyyah9ps437gsegpkyefvemqslj326atj6uqvk6322att2xscvn50pwv2g43q8v6m35qej6q4qkdsxxr8ktvrxw8gpw6t8qnpvhkjtymkxtwxzp4la69t6543p9a5ua76sdhkr38zsgegud2crdrzxs7ggufdd6yyz66jlykfzwvjkaw6zde803gyety00ls037dcvvuuqj4q7eh6y3e4nm8vzmshze3ngx9zfqfl2y8n2t4qpehx5dgxce7777x9xmgqdveqfnwvkc7ujxg0cam5wmpkjjg8trc5qtwx5pdcmdkd8wvvz5p9fhusmqzxyngearvuwmuewd35xxa2cym9ppfrkkz25wep09phn3nqetudckfpxrmya2qg5ectx73j8zttjnw7wpfnhl8thp3yk32nwgdhqcj294952w90ysnsxc9vq57gnqwhqcp4h74nwm4yw8gu3x0s7gtms6mkgd8zmy9ywxc3f2djqqchx3vsw9hcp0tz6v3hzqlm24vftdq47fufcjpg3htedyzu9q6y3qhr43g0hnaqv7e6x37ah9wfnyyn6rujazxghkleqau23cdldt5fjjtwlz0pt94w3jgnq78u5ppaqkxkrz2hdk0vf0fxf9nr6ykpmgm0spjqall39ux8xa2zvq2q95jg0v2sd3mw6skatp9zaqs73wsw8gxswhms3v6x293f498r6ye32geyd7nwz7vl6vgex7ffuv44az6pym7szjfgqjurayp5mehj2ekp9mrkxxyh4zlfdacxjcgxmal2lxl245nn7cwwj3ckajkrhensher5ecc8knjuag6e78kkuzzv2lk7z5086ckkp5rty05hzf9v8jfs4ukjksq9ct438getag632huw77qpgvfz83jhl6f8a22vej959x5pgecldrnu9lrnrxytgdmkvwhuc72shpewluh0jvqxx6wshz5maacuvsg6zzj3u8lke93726zhatf4devgngzh6cpqn3yc9r3r2a7g5dfkcp4wtg9y6rgvyht7f6fh4e25zqxenpfvv7623ddsmpcdaahfwkn57au25j6evgqqweum9yt0meexg2nzr0t66ks0jkp3vnc0slj29gsqw5ads7wkszsgq3ygfecgq0u3fpskkkf6qt8mda2v0ymrmr7nngv42g7t5g5ctwt73lyef8w8f3fujj5z8xwsype5xxj5d5z8vmzxde0najtwn33t6azslt3q45wsjqexvdaf0ts8dheq8e3ht8y6y7dgjfug9sglf4czjdswgmh258qf4wwsfnn0atgydq22gpgdv7scmtfrvumsn74d86g9a4qpn674tqrwt7an2v4l8epthh5tvlh08uafu74ufqfzc4njyun7dtdk8xag8yzrpfzk2ld6aceuw6wc07dr594ftuv"
      AGE_IDENTITY="$HOME/.config/age/hermes-backup-key.txt"
      BACKUP_PARENT="$HOME/Backups"
      BACKUP_DIR="$BACKUP_PARENT/Hermes"

      umask 077

      ${requireGhAuth}

      state=""
      if ! state="$(gh api "/user/codespaces/$CODESPACE" --jq '.state')"; then
        echo "error: failed to query Codespace state." >&2
        exit 1
      fi
      if [[ "$state" != "Available" ]]; then
        echo "Codespace $CODESPACE is not running (state: $state); skipping backup."
        exit 0
      fi

      ${requireSshAlias}

      if [[ ! -f "$AGE_IDENTITY" || ! -r "$AGE_IDENTITY" ]]; then
        echo "error: age private identity not found or unreadable at $AGE_IDENTITY." >&2
        exit 1
      fi

      mkdir -p "$HOME/.cache"
      exec 9>"$HOME/.cache/hermes-backup.lock"
      chmod 600 "$HOME/.cache/hermes-backup.lock"
      if ! flock -n 9; then
        echo "Another Hermes backup is already running; skipping."
        exit 0
      fi

      workdir=""
      remote_zip=""
      remote_cleaned=0
      local_zip=""
      remote_log=""
      age_tmp=""
      verify_zip=""
      staging_archive=""
      cleanup() {
        rc=$?
        trap - EXIT
        if [[ -n "$remote_zip" && "$remote_cleaned" -eq 0 ]]; then
          timeout 20 ssh -o BatchMode=yes -o ConnectTimeout=10 "$ALIAS" unlink "$remote_zip" >/dev/null 2>&1 || true
        fi
        for f in "$local_zip" "$remote_log" "$age_tmp" "$verify_zip" "$staging_archive"; do
          if [[ -n "$f" && -f "$f" ]]; then
            unlink "$f" 2>/dev/null || true
          fi
        done
        if [[ -n "$workdir" && -d "$workdir" ]]; then
          rmdir "$workdir" 2>/dev/null || true
        fi
        exit "$rc"
      }
      trap cleanup EXIT

      workdir="$(mktemp -d /tmp/hermes-backup.XXXXXX)"
      chmod 700 "$workdir"
      remote_zip="/tmp/$(basename "$workdir").zip"
      local_zip="$workdir/hermes-backup.zip"
      remote_log="$workdir/remote-backup.log"
      age_tmp="$workdir/hermes-backup.zip.age"
      verify_zip="$workdir/verify.zip"

      echo "Running full Hermes backup in Codespace $CODESPACE..."
      if ! timeout 3600 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" "umask 077 && hermes backup --output '$remote_zip'" >"$remote_log" 2>&1; then
        echo "error: remote Hermes backup failed in Codespace $CODESPACE." >&2
        tail -n 20 "$remote_log" >&2 || true
        exit 1
      fi
      if ! timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" chmod 600 "$remote_zip" >/dev/null 2>&1; then
        echo "warning: could not restrict temporary remote archive permissions." >&2
      fi

      echo "Transferring backup archive over SSH..."
      if ! timeout 3600 scp -q -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS:$remote_zip" "$local_zip" >"$remote_log" 2>&1; then
        echo "error: failed to transfer backup archive from Codespace." >&2
        tail -n 20 "$remote_log" >&2 || true
        exit 1
      fi
      chmod 600 "$local_zip"
      if [[ ! -s "$local_zip" ]]; then
        echo "error: transferred backup archive is empty." >&2
        exit 1
      fi
      if timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" unlink "$remote_zip" >/dev/null 2>&1; then
        remote_cleaned=1
      else
        echo "warning: failed to remove temporary archive $remote_zip from Codespace." >&2
      fi

      echo "Encrypting backup with age..."
      if ! age --encrypt --recipient "$AGE_RECIPIENT" --output "$age_tmp" "$local_zip" >/dev/null 2>&1; then
        echo "error: failed to encrypt backup with age." >&2
        exit 1
      fi
      chmod 600 "$age_tmp"

      mkdir -p "$BACKUP_DIR"
      chmod 700 "$BACKUP_PARENT" "$BACKUP_DIR"
      timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
      final_archive="$BACKUP_DIR/hermes-backup-$timestamp.zip.age"
      if [[ -e "$final_archive" ]]; then
        echo "error: backup archive $final_archive already exists." >&2
        exit 1
      fi
      staging_archive="$(mktemp "$BACKUP_DIR/.hermes-backup.XXXXXX")"
      chmod 600 "$staging_archive"
      install -m 600 -- "$age_tmp" "$staging_archive"
      mv -- "$staging_archive" "$final_archive"
      staging_archive=""

      echo "Verifying encrypted backup..."
      if ! age --decrypt --identity "$AGE_IDENTITY" --output "$verify_zip" "$final_archive" >/dev/null 2>&1; then
        unlink "$final_archive" 2>/dev/null || true
        echo "error: encrypted backup could not be decrypted for verification." >&2
        exit 1
      fi
      chmod 600 "$verify_zip"
      if ! unzip -tq "$verify_zip" >/dev/null 2>&1; then
        unlink "$final_archive" 2>/dev/null || true
        echo "error: decrypted backup is not a valid ZIP archive." >&2
        exit 1
      fi

      kept=0
      pruned=0
      while IFS= read -r name; do
        [[ -n "$name" ]] || continue
        kept=$((kept + 1))
        if (( kept > 14 )); then
          if unlink "$BACKUP_DIR/$name"; then
            pruned=$((pruned + 1))
          else
            echo "warning: failed to prune old backup $BACKUP_DIR/$name" >&2
          fi
        fi
      done < <(find "$BACKUP_DIR" -maxdepth 1 -type f -name 'hermes-backup-*.zip.age' -printf '%f\n' | sort -r)

      size="$(stat -c '%s' "$final_archive")"
      echo "Backup complete:"
      echo "  Path: $final_archive"
      echo "  Timestamp: $timestamp (UTC)"
      echo "  Size: $size bytes"
      if (( pruned > 0 )); then
        echo "  Retained newest 14 verified encrypted backups; pruned $pruned older archive(s)."
      fi
    '';
  };

  hermesRestore = writeShellApplication {
    name = "hermes-restore";
    runtimeInputs = with pkgs; [
      age
      coreutils
      gh
      gnugrep
      openssh
      unzip
    ];
    text = ''
      CODESPACE="${codespaceName}"
      ALIAS="cs.${codespaceName}.main"
      AGE_IDENTITY="$HOME/.config/age/hermes-backup-key.txt"

      umask 077

      usage() {
        echo "Usage: hermes-restore <backup.zip.age>"
        echo "Decrypts a selected backup and restores it into the Hermes Codespace with 'hermes import'."
        echo "Requires explicit confirmation before changing the Codespace."
      }

      if [[ $# -eq 1 && ( "$1" == "-h" || "$1" == "--help" ) ]]; then
        usage
        exit 0
      fi
      if [[ $# -ne 1 ]]; then
        usage >&2
        exit 2
      fi
      archive="$1"
      if [[ ! -f "$archive" || ! -r "$archive" ]]; then
        echo "error: backup archive not found or unreadable: $archive" >&2
        exit 1
      fi

      ${requireGhAuth}

      if [[ ! -f "$AGE_IDENTITY" || ! -r "$AGE_IDENTITY" ]]; then
        echo "error: age private identity not found or unreadable at $AGE_IDENTITY." >&2
        exit 1
      fi

      ${requireSshAlias}

      state=""
      if ! state="$(gh api "/user/codespaces/$CODESPACE" --jq '.state')"; then
        echo "error: failed to query Codespace state." >&2
        exit 1
      fi
      if [[ "$state" != "Available" ]]; then
        echo "error: Codespace $CODESPACE is not running (state: $state). Run hermes-up first." >&2
        exit 1
      fi

      echo "WARNING: restoring will overwrite Hermes data in Codespace $CODESPACE."
      echo "Archive: $archive"
      if ! read -r -p "Type RESTORE to continue: " confirmation; then
        echo
        echo "Restore cancelled."
        exit 1
      fi
      if [[ "$confirmation" != "RESTORE" ]]; then
        echo "Restore cancelled."
        exit 1
      fi

      workdir=""
      local_zip=""
      transfer_log=""
      remote_zip=""
      remote_cleaned=0
      cleanup() {
        rc=$?
        trap - EXIT
        if [[ -n "$remote_zip" && "$remote_cleaned" -eq 0 ]]; then
          timeout 20 ssh -o BatchMode=yes -o ConnectTimeout=10 "$ALIAS" unlink "$remote_zip" >/dev/null 2>&1 || true
        fi
        for f in "$local_zip" "$transfer_log"; do
          if [[ -n "$f" && -f "$f" ]]; then
            unlink "$f" 2>/dev/null || true
          fi
        done
        if [[ -n "$workdir" && -d "$workdir" ]]; then
          rmdir "$workdir" 2>/dev/null || true
        fi
        exit "$rc"
      }
      trap cleanup EXIT

      workdir="$(mktemp -d /tmp/hermes-restore.XXXXXX)"
      chmod 700 "$workdir"
      local_zip="$workdir/hermes-restore.zip"
      transfer_log="$workdir/transfer.log"
      remote_zip="/tmp/$(basename "$workdir").zip"

      echo "Decrypting backup..."
      if ! age --decrypt --identity "$AGE_IDENTITY" --output "$local_zip" "$archive" >/dev/null 2>&1; then
        echo "error: failed to decrypt backup archive with $AGE_IDENTITY." >&2
        exit 1
      fi
      chmod 600 "$local_zip"
      if ! unzip -tq "$local_zip" >/dev/null 2>&1; then
        echo "error: decrypted backup is not a valid ZIP archive." >&2
        exit 1
      fi

      echo "Transferring backup to Codespace over SSH..."
      if ! timeout 3600 scp -q -o BatchMode=yes -o ConnectTimeout=15 "$local_zip" "$ALIAS:$remote_zip" >"$transfer_log" 2>&1; then
        echo "error: failed to transfer restore archive to Codespace." >&2
        tail -n 20 "$transfer_log" >&2 || true
        exit 1
      fi
      if ! timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" chmod 600 "$remote_zip" >/dev/null 2>&1; then
        echo "warning: could not restrict temporary remote restore archive permissions." >&2
      fi

      echo "Running 'hermes import' in Codespace $CODESPACE..."
      if ! ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" hermes import "$remote_zip"; then
        echo "error: hermes import failed or was cancelled." >&2
        exit 1
      fi
      if timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 "$ALIAS" unlink "$remote_zip" >/dev/null 2>&1; then
        remote_cleaned=1
      else
        echo "warning: failed to remove temporary restore archive $remote_zip from Codespace." >&2
      fi
      echo "Restore completed."
    '';
  };

  hermesDown = writeShellApplication {
    name = "hermes-down";
    runtimeInputs = with pkgs; [
      coreutils
      gh
      gnugrep
      hermesBackup
    ];
    text = ''
      CODESPACE="${codespaceName}"

      skip_backup=0
      for arg in "$@"; do
        case "$arg" in
          --skip-backup)
            skip_backup=1
            ;;
          -h|--help)
            echo "Usage: hermes-down [--skip-backup]"
            echo "Runs an external Hermes backup, closes Hermes Desktop, then stops the Codespace."
            echo "  --skip-backup  Emergency shutdown without backup (warning)."
            exit 0
            ;;
          *)
            echo "error: unknown option: $arg" >&2
            echo "Usage: hermes-down [--skip-backup]" >&2
            exit 2
            ;;
        esac
      done

      ${findHermesPids}

      echo "Checking GitHub CLI authentication..."
      scopes="$(gh auth status --hostname github.com --json hosts --jq '.hosts | to_entries[] | .value[] | select(.active == true) | .scopes' 2>/dev/null || true)"
      if [[ -z "$scopes" ]]; then
        echo "error: GitHub CLI is not authenticated for github.com." >&2
        echo "Run: gh auth login" >&2
        exit 1
      fi
      if ! grep -Eq '(^|,[[:space:]]*)codespace([[:space:]]*,|$)' <<< "$scopes"; then
        echo "error: GitHub CLI token is missing the 'codespace' scope." >&2
        echo "Run: gh auth refresh -h github.com -s codespace" >&2
        exit 1
      fi

      if (( skip_backup )); then
        echo "WARNING: --skip-backup specified; stopping Codespace $CODESPACE without an external backup." >&2
      else
        echo "Running external Hermes backup before shutdown..."
        if ! hermes-backup; then
          echo "error: external Hermes backup failed; aborting shutdown." >&2
          echo "Fix the backup error or use 'hermes-down --skip-backup' for an emergency shutdown without backup." >&2
          exit 1
        fi
      fi

      echo "Checking for a running Hermes Desktop..."
      pids="$(find_hermes_pids)"
      if [[ -z "$pids" ]]; then
        echo "Hermes Desktop is not running."
      else
        while IFS= read -r pid; do
          [[ -n "$pid" ]] || continue
          if ! kill -TERM "$pid" 2>/dev/null; then
            echo "error: could not send SIGTERM to Hermes Desktop (PID $pid)." >&2
            exit 1
          fi
        done <<< "$pids"

        echo "Waiting for Hermes Desktop to close gracefully..."
        deadline=$((SECONDS + 15))
        remaining="$(find_hermes_pids)"
        while [[ -n "$remaining" ]] && (( SECONDS < deadline )); do
          sleep 1
          remaining="$(find_hermes_pids)"
        done
        if [[ -n "$remaining" ]]; then
          echo "error: Hermes Desktop did not close within 15s; not stopping the Codespace." >&2
          exit 1
        fi
        echo "Hermes Desktop closed gracefully."
      fi

      echo "Stopping Codespace $CODESPACE..."
      if ! gh codespace stop -c "$CODESPACE"; then
        echo "error: gh codespace stop failed for $CODESPACE." >&2
        exit 1
      fi
      echo "Codespace stopped. No Codespace files or local Hermes/SSH data were deleted."
    '';
  };
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "~/.ssh/hermes-codespace" ];
  };

  home.packages = [
    pkgs.age
    hermesUp
    hermesDown
    hermesBackup
    hermesRestore
  ];

  systemd.user.services.hermes-backup = {
    Unit.Description = "Back up the running Hermes Codespace to an encrypted local archive";
    Service = {
      Type = "oneshot";
      ExecStart = "${hermesBackup}/bin/hermes-backup";
    };
  };

  systemd.user.timers.hermes-backup = {
    Unit.Description = "Daily encrypted backup of the Hermes Codespace";
    Timer = {
      OnCalendar = "daily";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}

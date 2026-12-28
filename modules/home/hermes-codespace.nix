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

  hermesDown = writeShellApplication {
    name = "hermes-down";
    runtimeInputs = with pkgs; [
      coreutils
      gh
      gnugrep
    ];
    text = ''
      CODESPACE="${codespaceName}"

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
    hermesUp
    hermesDown
  ];
}

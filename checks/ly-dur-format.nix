{ pkgs, asset }:

pkgs.runCommand "check-ly-dur-format"
  {
    nativeBuildInputs = [
      pkgs.gzip
      pkgs.jq
    ];
  }
  ''
    set -eu
    gzip -dc ${asset} > movie.json

    jq -e '
      def isint: type == "number" and (tostring | test("^-?[0-9]+$"));
      def isnum: type == "number";

      .DurMovie as $m |
      ($m | type == "object") and
      ($m.formatVersion | isint and . == 7) and
      ($m.colorFormat == "16" or $m.colorFormat == "256") and
      ($m.encoding == "utf-8") and
      ($m.framerate | isnum and . > 0) and
      ($m.sizeX | isint and . > 0) and
      ($m.sizeY | isint and . > 0) and
      ($m.frames | type == "array" and length > 0) and
      all($m.frames[];
        (.frameNumber | isint) and
        (.delay | isnum) and
        (.contents | type == "array" and length == $m.sizeY) and
        (.colorMap | type == "array" and length == $m.sizeX) and
        all(.contents[]; type == "string" and (explode | length) == $m.sizeX) and
        all(.colorMap[];
          type == "array" and length == $m.sizeY and
          all(.[];
            type == "array" and length == 2 and
            all(.[]; isint and . >= -1 and . <= 255)
          )
        )
      )
    ' movie.json > /dev/null

    # Ly 1.5.0 reads DurMovie.framerate via Json.Value.float directly. An
    # integer JSON token (e.g. 3) panics, even though Durdraw v7 calls it a number.
    framerate=$(jq -r '.DurMovie.framerate | tostring' movie.json)
    case "$framerate" in
      *.*) ;;
      *)
        echo "DurMovie.framerate must be a JSON float literal (e.g. 3.0); got: $framerate" >&2
        exit 1
        ;;
    esac

    touch "$out"
  ''

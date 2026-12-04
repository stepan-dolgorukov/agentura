{
  lib,
  symlinkJoin,
  makeShellWrapper,
  ponytail,
  runCommand,
  writeText,
  writeShellApplication,
  jq,
  nodejs,
  codex,
}:
let
  overrides = [
    "check_for_update_on_startup=false"
    "analytics.enabled=false"
    "feedback.enabled=false"
    "memories.generate_memories=false"
    "memories.use_memories=false"
    "features.memories=false"
    "otel.exporter=none"
    "otel.trace_exporter=none"
    "otel.metrics_exporter=none"
  ];

  marketplace = runCommand "ponytail-codex-marketplace" { } ''
    mkdir -p $out/.agents/plugins $out/plugins
    ln -s ${ponytail} $out/plugins/ponytail
    cp ${
      writeText "marketplace.json" (builtins.toJSON {
        name = "ponytail";
        interface.displayName = "Ponytail";
        plugins = [
          {
            name = "ponytail";
            source = {
              source = "local";
              path = "./plugins/ponytail";
            };
            policy = {
              installation = "AVAILABLE";
              authentication = "ON_INSTALL";
            };
            category = "Productivity";
          }
        ];
      })
    } $out/.agents/plugins/marketplace.json
  '';

  installPonytail = writeShellApplication {
    name = "codex-install-ponytail";
    text = ''
      codex=${lib.getExe codex}
      src=${marketplace}/plugins/ponytail
      if ! list=$("$codex" plugin list --json 2>/dev/null); then
        echo "codex: не удалось прочитать список плагинов" >&2
        exit 0
      fi
      if printf '%s' "$list" | ${lib.getExe jq} -e --arg src "$src" \
        '.installed[]? | select(.pluginId == "ponytail@ponytail" and .enabled == true and .source.path == $src)' \
        >/dev/null; then
        exit 0
      fi
      "$codex" plugin remove ponytail@ponytail >/dev/null 2>&1 || true
      "$codex" plugin marketplace remove ponytail >/dev/null 2>&1 || true
      "$codex" plugin marketplace add ${marketplace} >/dev/null 2>&1 &&
        "$codex" plugin add ponytail@ponytail >/dev/null 2>&1 ||
        echo "codex: не удалось установить плагин ponytail" >&2
    '';
  };
in
symlinkJoin {
  inherit (codex) name;
  paths = [ codex ];
  nativeBuildInputs = [ makeShellWrapper ];
  postBuild = ''
    rm $out/bin/codex
    makeWrapper ${lib.getExe codex} $out/bin/codex \
      --prefix PATH : ${lib.makeBinPath [ nodejs ]} \
      ${lib.concatMapStringsSep " \\\n      " (
        flag: "--add-flags -c --add-flags ${lib.escapeShellArg flag}"
      ) overrides} \
      --run "${lib.getExe installPonytail} || true"
  '';
}

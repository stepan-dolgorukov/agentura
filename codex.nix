{
  lib,
  pkgs,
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
  plugins = import ./plugins.nix { inherit pkgs; };
  mcp = plugins.forContext "codex";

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
        echo "codex: failed to read the plugin list" >&2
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
        echo "codex: failed to install the ponytail plugin" >&2
    '';
  };

  agenturaMarketplace = runCommand "agentura-research-marketplace" { } ''
    mkdir -p $out/.agents/plugins $out/plugins
    ln -s ${plugins.pluginDir} $out/plugins/agentura-research
    cp ${
      writeText "marketplace.json" (builtins.toJSON {
        name = "agentura-research";
        interface.displayName = "Agentura Research";
        plugins = [
          {
            name = "agentura-research";
            source = {
              source = "local";
              path = "./plugins/agentura-research";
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

  installAgenturaPlugin = writeShellApplication {
    name = "codex-install-agentura-plugin";
    text = ''
      codex=${lib.getExe codex}
      src=${agenturaMarketplace}/plugins/agentura-research
      if ! list=$("$codex" plugin list --json 2>/dev/null); then
        echo "codex: failed to read the plugin list" >&2
        exit 0
      fi
      if printf '%s' "$list" | ${lib.getExe jq} -e --arg src "$src" \
        '.installed[]? | select(.pluginId == "agentura-research@agentura-research" and .enabled == true and .source.path == $src)' \
        >/dev/null; then
        exit 0
      fi
      "$codex" plugin remove agentura-research@agentura-research >/dev/null 2>&1 || true
      "$codex" plugin marketplace remove agentura-research >/dev/null 2>&1 || true
      "$codex" plugin marketplace add ${agenturaMarketplace} >/dev/null 2>&1 &&
        "$codex" plugin add agentura-research@agentura-research >/dev/null 2>&1 ||
        echo "codex: failed to install the agentura-research plugin" >&2
    '';
  };

  envFlags = env: lib.concatMapStrings (
    name: "--env ${lib.escapeShellArg "${name}=${env.${name}}"} "
  ) (lib.attrNames env);

  addMcp =
    name: server:
    if server ? url then
      ''
        "$codex" mcp remove ${name} >/dev/null 2>&1 || true
        printf '\n[mcp_servers.%s]\nurl = "%s"\n' ${lib.escapeShellArg name} ${lib.escapeShellArg server.url} >> "$HOME/.codex/config.toml"
      ''
    else
      ''
        "$codex" mcp remove ${name} >/dev/null 2>&1 || true
        "$codex" mcp add ${envFlags (server.env or { })}${name} -- ${
          lib.escapeShellArgs ([ server.command ] ++ server.args)
        } >/dev/null
      '';

  installMcp = writeShellApplication {
    name = "codex-install-mcp";
    text = ''
      codex=${lib.getExe codex}
      stamp="$HOME/.codex/.agentura-mcp-${mcp.hash}"
      [ -e "$stamp" ] && exit 0
      mkdir -p "$HOME/.codex"
      touch "$HOME/.codex/config.toml"
      ${lib.concatStrings (lib.mapAttrsToList addMcp mcp.servers)}
      mkdir -p "$(dirname "$stamp")"
      : >"$stamp"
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
      --set MCP_TIMEOUT 300000 \
      --prefix PATH : ${lib.makeBinPath (plugins.packages ++ [ nodejs ])} \
      ${lib.concatMapStringsSep " \\\n      " (
        flag: "--add-flags -c --add-flags ${lib.escapeShellArg flag}"
      ) overrides} \
      --run "${lib.getExe installPonytail} || true" \
      --run "${lib.getExe installAgenturaPlugin} || true" \
      --run "${lib.getExe installMcp} || true"
  '';
}

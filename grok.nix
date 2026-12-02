{
  lib,
  pkgs,
  symlinkJoin,
  makeShellWrapper,
  ponytail,
  fetchurl,
  writeShellApplication,
  writeText,
  jq,
  grok-build,
  python3,
}:
let
  plugins = import ./plugins.nix { inherit pkgs; };
  mcp = plugins.forContext "grok";

  version = "1.0.41";
  hash = "sha256-nOA+0j4W6gEHK0SWJj1iE6J4meHj4QfwCNNu34LnBAc=";

  package = grok-build.overrideAttrs {
    inherit version;
    src = fetchurl {
      url = "https://storage.googleapis.com/grok-build-public-artifacts/cli/grok-${version}-linux-x86_64";
      inherit hash;
    };
  };

  privacyScript = writeText "grok-privacy.py" (builtins.readFile ./grok-privacy.py);

  # [harness] is not accepted via GROK_CONFIG — only config.toml.
  privacyConfig = writeShellApplication {
    name = "grok-privacy-config";
    text = ''
      cfg="''${GROK_HOME:-$HOME/.grok}/config.toml"
      ${python3.withPackages (ps: [ ps.tomlkit ])}/bin/python ${privacyScript} "$cfg"
    '';
  };

  installPonytail = writeShellApplication {
    name = "grok-install-ponytail";
    text = ''
    grok=${package}/bin/grok
    src=${ponytail}
    if ! list=$("$grok" plugin list --json 2>/dev/null); then
      echo "grok: failed to read the plugin list" >&2
      exit 0
    fi
    if printf '%s' "$list" | ${lib.getExe jq} -e --arg src "$src" 'any(.[]; .source == $src)' >/dev/null; then
      exit 0
    fi
    "$grok" plugin uninstall ponytail >/dev/null 2>&1 || true
    "$grok" plugin install "$src" --trust >/dev/null 2>&1 &&
      "$grok" plugin enable ponytail >/dev/null 2>&1 ||
      echo "grok: failed to install the ponytail plugin" >&2
    '';
  };

  envFlags = env: lib.concatMapStrings (
    name: "-e ${lib.escapeShellArg "${name}=${env.${name}}"} "
  ) (lib.attrNames env);

  addMcp =
    name: server:
    if server ? url then
      ''
        "$grok" mcp remove ${name} >/dev/null 2>&1 || true
        "$grok" mcp add --transport http ${name} ${lib.escapeShellArg server.url} >/dev/null
      ''
    else
      ''
        "$grok" mcp remove ${name} >/dev/null 2>&1 || true
        "$grok" mcp add ${envFlags (server.env or { })}${name} -- ${
          lib.escapeShellArgs ([ server.command ] ++ server.args)
        } >/dev/null
      '';

  installMcp = writeShellApplication {
    name = "grok-install-mcp";
    text = ''
      grok=${lib.getExe package}
      stamp="$HOME/.grok/.agentura-mcp-${mcp.hash}"
      [ -e "$stamp" ] && exit 0
      ${lib.concatStrings (lib.mapAttrsToList addMcp mcp.servers)}
      mkdir -p "$(dirname "$stamp")"
      : >"$stamp"
    '';
  };

  installPlugin = writeShellApplication {
    name = "grok-install-agentura-plugin";
    text = ''
      grok=${lib.getExe package}
      src=${plugins.pluginDir}
      stamp="$HOME/.grok/.agentura-plugin-${plugins.pluginHash}"
      [ -e "$stamp" ] && exit 0
      "$grok" plugin uninstall agentura-research >/dev/null 2>&1 || true
      "$grok" plugin install "$src" --trust >/dev/null 2>&1 &&
        "$grok" plugin enable agentura-research >/dev/null 2>&1 &&
        { mkdir -p "$(dirname "$stamp")"; : >"$stamp"; } ||
        echo "grok: failed to install the agentura-research plugin" >&2
    '';
  };
in
symlinkJoin {
  inherit (package) name;
  paths = [ package ];
  nativeBuildInputs = [ makeShellWrapper ];
  postBuild = ''
    wrapProgram $out/bin/grok \
      --set GROK_TELEMETRY_ENABLED false \
      --set GROK_TELEMETRY_MIXPANEL_ENABLED false \
      --set GROK_TELEMETRY_TRACE_UPLOAD false \
      --set GROK_ERROR_REPORTING false \
      --set GROK_FEEDBACK_ENABLED false \
      --set GROK_MEMORY false \
      --set GROK_DISABLE_AUTOUPDATER 1 \
      --set GROK_CAMPAIGNS 0 \
      --set GROK_PROMPT_SUGGESTIONS 0 \
      --set GROK_TITLE_REFRESH 0 \
      --set GROK_TURN_SUMMARY 0 \
      --set GROK_SESSION_RECAP 0 \
      --set GROK_RESPECT_GITIGNORE 1 \
      --set GROK_THEME terminal \
      --set GROK_TERMINAL_THEME 1 \
      --set MCP_TIMEOUT 300000 \
      --run "${lib.getExe privacyConfig} || true" \
      --run "${lib.getExe installPonytail} || true" \
      --run "${lib.getExe installMcp} || true" \
      --run "${lib.getExe installPlugin} || true" \
      --prefix PATH : ${lib.makeBinPath plugins.packages}
  '';
}

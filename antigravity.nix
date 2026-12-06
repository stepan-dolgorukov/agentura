{
  lib,
  pkgs,
  symlinkJoin,
  makeShellWrapper,
  ponytail,
  fetchurl,
  writeShellApplication,
  jq,
  antigravity-cli,
}:
let
  plugins = import ./plugins.nix { inherit pkgs; };
  mcp = plugins.forContext "ide-assistant";
  version = "1.2.12";
  build = "4585245538910208";
  sha512 = "8604c5a68ca6242d93eaec24b77c56cd71d62d61b832323cb9fd01aebcfff3360cf875d0066c7c48efbe238fb383b0dc3b2f24b4f23de784da7758fc35009b7c";

  package = antigravity-cli.overrideAttrs {
    inherit version;
    src = fetchurl {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${version}-${build}/linux-x64/cli_linux_x64.tar.gz";
      inherit sha512;
    };
  };

  config = {
    ".gemini/antigravity-cli/settings.json".showFeedbackSurvey = false;
  };

  enforceConfig = writeShellApplication {
    name = "agy-enforce-config";
    excludeShellChecks = [ "SC2016" ];
    text = ''
    merge() {
      local file="$HOME/$1" overrides="$2" tmp
      local jq=${lib.getExe jq}

      if [ -s "$file" ] && "$jq" -e --argjson o "$overrides" \
           '. as $s | $o | to_entries | all(.value == $s[.key])' "$file" >/dev/null 2>&1; then
        return
      fi
      if [ -L "$file" ]; then
        echo "agy: $file is a symlink, leaving it unchanged; set it manually: $overrides" >&2
        return
      fi

      mkdir -p "$(dirname "$file")"
      [ -s "$file" ] || echo '{}' >"$file"
      tmp=$(mktemp "$file.XXXXXX")
      if "$jq" --argjson o "$overrides" '. + $o' "$file" >"$tmp"; then
        mv "$tmp" "$file"
      else
        echo "agy: failed to parse $file, NOT applied: $overrides" >&2
        rm -f "$tmp"
      fi
    }

    ${lib.concatStrings (
      lib.mapAttrsToList (file: overrides: ''
        merge ${lib.escapeShellArg file} ${lib.escapeShellArg (builtins.toJSON overrides)}
      '') config
    )}
    '';
  };

  installPonytail = writeShellApplication {
    name = "agy-install-ponytail";
    text = ''
    dest="$HOME/.gemini/config/plugins/ponytail"
    stamp="$dest/.agentura-source"
    if [ "$(cat "$stamp" 2>/dev/null || true)" = "${ponytail}" ]; then
      exit 0
    fi
    ${package}/bin/agy plugin install ${ponytail} >/dev/null 2>&1 &&
      printf '%s\n' ${ponytail} >"$stamp" ||
      echo "agy: failed to install the ponytail plugin" >&2
    '';
  };

  envFlags = env: lib.concatMapStrings (
    name: "-e ${lib.escapeShellArg "${name}=${env.${name}}"} "
  ) (lib.attrNames env);

  addMcp =
    name: server:
    if server ? url then
      ''
        ${package}/bin/agy mcp remove ${name} >/dev/null 2>&1 || true
        ${package}/bin/agy mcp add ${name} ${lib.escapeShellArg server.url} >/dev/null
      ''
    else
      ''
        ${package}/bin/agy mcp remove ${name} >/dev/null 2>&1 || true
        ${package}/bin/agy mcp add ${envFlags (server.env or { })}${name} -- ${
          lib.escapeShellArgs ([ server.command ] ++ server.args)
        } >/dev/null
      '';

  installMcp = writeShellApplication {
    name = "agy-install-mcp";
    text = ''
      stamp="$HOME/.gemini/config/.agentura-mcp-${mcp.hash}"
      [ -e "$stamp" ] && exit 0
      ${lib.concatStrings (lib.mapAttrsToList addMcp mcp.servers)}
      mkdir -p "$(dirname "$stamp")"
      : >"$stamp"
    '';
  };

  installPlugin = writeShellApplication {
    name = "agy-install-agentura-plugin";
    text = ''
      dest="$HOME/.gemini/config/plugins/agentura-research"
      stamp="$dest/.agentura-source"
      if [ "$(cat "$stamp" 2>/dev/null || true)" = "${plugins.pluginDir}" ]; then
        exit 0
      fi
      ${package}/bin/agy plugin uninstall agentura-research >/dev/null 2>&1 || true
      ${package}/bin/agy plugin install ${plugins.pluginDir} >/dev/null 2>&1 &&
        ${package}/bin/agy plugin enable agentura-research >/dev/null 2>&1 &&
        printf '%s\n' ${plugins.pluginDir} >"$stamp" ||
        echo "agy: failed to install the agentura-research plugin" >&2
    '';
  };
in
symlinkJoin {
  inherit (package) name;
  paths = [ package ];
  nativeBuildInputs = [ makeShellWrapper ];
  postBuild = ''
    wrapProgram $out/bin/agy \
      --set AGY_CLI_DISABLE_AUTO_UPDATE true \
      --set MCP_TIMEOUT 300000 \
      --run "${lib.getExe enforceConfig} || true" \
      --run "${lib.getExe installPonytail} || true" \
      --run "${lib.getExe installMcp} || true" \
      --run "${lib.getExe installPlugin} || true" \
      --prefix PATH : ${lib.makeBinPath plugins.packages}
  '';
}

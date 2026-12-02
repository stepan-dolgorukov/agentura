{
  pkgs,
}:
let
  inherit (pkgs) lib;

  python = pkgs.python3;
  uv = pkgs.uv;

  # Python servers run through uvx with pinned versions.
  # Packages are downloaded into the user cache on the first server start.
  uvx =
    {
      name,
      package,
      version,
      exe ? package,
    }:
    pkgs.writeShellApplication {
      name = "agentura-${name}";
      runtimeInputs = [
        uv
        python
      ];
      text = ''
        export UV_PYTHON_DOWNLOADS=never
        export UV_CACHE_DIR="''${XDG_CACHE_HOME:-$HOME/.cache}/agentura/uv"
        exec ${uv}/bin/uvx \
          --python ${python}/bin/python3 \
          --from ${lib.escapeShellArg "${package}==${version}"} \
          ${exe} "$@"
      '';
    };

  serena = uvx {
    name = "serena";
    package = "serena-agent";
    version = "2.1.0";
    exe = "serena";
  };

  zotero = uvx {
    name = "zotero";
    package = "zotero-mcp-server";
    version = "0.17.4";
    exe = "zotero-mcp";
  };

  arxiv = uvx {
    name = "arxiv";
    package = "arxiv-mcp-server";
    version = "0.8.2";
    exe = "arxiv-mcp-server";
  };

  semgrep = uvx {
    name = "semgrep";
    package = "semgrep";
    version = "1.187.0";
    exe = "semgrep";
  };

  markitdown = uvx {
    name = "markitdown";
    package = "markitdown[pdf,docx,pptx,xlsx]";
    version = "0.1.9";
    exe = "markitdown";
  };

  # Servers from plugins-installation.md that can run locally
  # or be connected as a remote HTTP MCP.
  serversFor =
    context:
    {
      agentura-serena = {
        command = "${serena}/bin/agentura-serena";
        args = [
          "start-mcp-server"
          "--context=${context}"
          "--project-from-cwd"
        ];
      };

      agentura-semgrep = {
        command = "${semgrep}/bin/agentura-semgrep";
        args = [ "mcp" ];
      };

      agentura-zotero = {
        command = "${zotero}/bin/agentura-zotero";
        args = [ "serve" ];
        env.ZOTERO_LOCAL = "true";
      };

      agentura-arxiv = {
        command = "${arxiv}/bin/agentura-arxiv";
        args = [ ];
      };

      agentura-context7.url = "https://mcp.context7.com/mcp";
      agentura-deepwiki.url = "https://mcp.deepwiki.com/mcp";
      agentura-openalex.url = "https://mcp.openalex.org/mcp";
    };

  claudeConfig =
    context:
    pkgs.writeText "agentura-mcp-${context}.json" (
      builtins.toJSON {
        mcpServers = lib.mapAttrs (
          _: server:
          if server ? url then
            {
              type = "http";
              inherit (server) url;
            }
          else
            {
              type = "stdio";
              inherit (server) command args;
              env = server.env or { };
            }
        ) (serversFor context);
      }
    );

  forContext =
    context:
    let
      servers = serversFor context;
    in
    {
      inherit servers;
      hash = builtins.hashString "sha256" (builtins.toJSON servers);
      claudeConfig = claudeConfig context;
    };

  anthropicSkills = pkgs.fetchFromGitHub {
    owner = "anthropics";
    repo = "skills";
    rev = "6e83444ffacecd38b93d1be8381967de84a427f6";
    hash = "sha256-px3KMfWa5pJ5FhlQPANn7wN17Fk5kKzk/SjuBwoU7iU=";
  };

  manifest = {
    name = "agentura-research";
    version = "1.0.0";
    description = "Agentura: Serena, Semgrep, Zotero, arXiv, OpenAlex, Vale, Typst and document skills.";
  };

  rootManifest = pkgs.writeText "agentura-plugin.json" (builtins.toJSON manifest);

  claudeManifest = pkgs.writeText "agentura-claude-plugin.json" (builtins.toJSON manifest);

  geminiManifest = pkgs.writeText "agentura-gemini-extension.json" (builtins.toJSON manifest);

  codexManifest = pkgs.writeText "agentura-codex-plugin.json" (
    builtins.toJSON (
      manifest
      // {
        skills = "./skills/";
        interface = {
          displayName = "Agentura Research";
          shortDescription = "Code intelligence and research writing tools";
          longDescription = "Serena, Semgrep, Zotero, arXiv, OpenAlex, Vale, Typst, MarkItDown and Anthropic document skills.";
          developerName = "Agentura";
          category = "Productivity";
          capabilities = [ "Instructions" ];
        };
      }
    )
  );

  pluginDir = pkgs.runCommand "agentura-research-plugin" { } ''
    mkdir -p $out/skills $out/.claude-plugin $out/.codex-plugin

    cp -r \
      ${anthropicSkills}/skills/docx \
      ${anthropicSkills}/skills/pdf \
      ${anthropicSkills}/skills/xlsx \
      ${anthropicSkills}/skills/doc-coauthoring \
      $out/skills/
    cp -r ${./skills}/. $out/skills/

    cp ${rootManifest} $out/plugin.json
    cp ${geminiManifest} $out/gemini-extension.json
    cp ${claudeManifest} $out/.claude-plugin/plugin.json
    cp ${codexManifest} $out/.codex-plugin/plugin.json
  '';

  pluginHash = builtins.hashString "sha256" (toString pluginDir);

  packages = [
    uv
    python
    semgrep
    markitdown
    pkgs.ast-grep
    pkgs.vale
    pkgs.typst
    pkgs.pandoc
  ];
in
{
  inherit forContext pluginDir pluginHash packages;
}

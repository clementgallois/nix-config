{ pkgs, config, ... }:
let
  opencode-sandboxed = pkgs.writeShellApplication {
    name = "opencode";
    runtimeInputs = [ pkgs.nono ];
    text = ''
      exec nono run \
        --rollback \
        --allow-cwd \
        --profile opencode-lan \
        --env-credential-map file:///run/secrets/litellm_api_key LITELLM_API_KEY \
        -- "${pkgs.opencode}/bin/opencode" --standalone "$@"
    '';
  };
in
{
  home.packages = [ pkgs.nono ];

  programs.opencode = {
    enable = true;
    package = opencode-sandboxed;
    settings = {
      autoshare = false;
      autoupdate = false;
      model = "litellm/auto-router";
      small_model = "litellm/auto-router";
      provider.litellm = {
        npm = "@ai-sdk/openai-compatible";
        options = {
          baseURL = "http://ai-lab.lan:4000/v1";
          #baseURL = "{env:LITELLM_BASE_URL}";
          apiKey = "{env:LITELLM_API_KEY}";
        };
        models.auto-router = {
          name = "Gemini Auto Router";
          # Obligatoire sur un provider custom pour pouvoir envoyer des images/screenshots
          modalities = {
            input = [
              "text"
              "image"
            ];
            output = [ "text" ];
          };
          # Plafond volontaire à 200k (même si Gemini monte à 1M) pour déclencher la compaction tôt
          limit = {
            context = 200000;
            output = 65536;
          };
        };
      };
    };
  };

  xdg.configFile."nono/profiles/opencode-lan.json".text = builtins.toJSON {
    extends = [ "nolabs-ai/opencode" ];
    # extends = [ "default" ];
    # Should allow loopback for opencode
    linux.isolate = {
      network = true;
      loopback = true;
    };
    filesystem = {
      read = [
        "/nix/store"
        "/run/current-system"
        "${config.xdg.configHome}/opencode"
      ];
      allow = [
        "${config.xdg.dataHome}/opencode"
        "${config.xdg.stateHome}/opencode"
        "${config.xdg.cacheHome}/opencode"
      ];
    };
    rollback = {
      exclude_patterns = [
        "${config.xdg.dataHome}/opencode"
        "${config.xdg.stateHome}/opencode"
        "${config.xdg.cacheHome}/opencode"

      ];
    };
    network = {
      allow_domain = [
        {
          domain = "ai-lab.lan";
          endpoints = [
            {
              method = "*";
              path = "/v1/**";
            }
          ];
          # endpoint_policy = {
          #   approve = [
          #     {
          #       "method" = "*";
          #       "path" = "/v1/**";
          #       "reason" = "repository access";
          #     }
          #   ];
          #   default = {
          #     "decision" = "deny";
          #   };
          # };
        }
      ];
    };
  };

  # Optionnel : si tu veux garder l'accès non sandboxé ponctuellement, `command opencode` contourne l'alias
  #programs.zsh.shellAliases.opencode = "nono run --rollback --allow-cwd --profile opencode-lan -- opencode --standalone";
}

{
  pkgs,
  config,
  lib,
  ...
}:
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

  profileBase = pkgs.writeText "opencode-lan-base.json" (
    builtins.toJSON {
      extends = [ "nolabs-ai/opencode" ];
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
        credentials = [ "litellm" ];
        custom_credentials.litellm = {
          upstream = ""; # injected via home activation
          credential_key = "file:///run/secrets/litellm_api_key";
          inject_header = "Authorization";
          credential_format = "Bearer {}";
          env_var = "LITELLM_API_KEY";
          endpoint_rules = [
            {
              method = "*";
              path = "/v1/**";
            }
          ];
        };
      };
    }
  );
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
          # baseURL = "http://ai-lab.lan:4000/v1";
          baseURL = "{env:LITELLM_BASE_URL}";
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

  home.activation.nonoOpencodeProfile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [[ -r /run/secrets/homelab_local_domain ]]; then
      domain="$(< /run/secrets/homelab_local_domain)"
      domain="''${domain//[[:space:]]/}"
      profile_dir="${config.xdg.configHome}/nono/profiles"
      profile_path="$profile_dir/opencode-lan.json"
      mkdir -p "$profile_dir"
      (
        umask 077
        ${pkgs.jq}/bin/jq \
          --arg url "https://litellm.$domain" \
          '.network.custom_credentials.litellm.upstream = $url' \
          "${profileBase}" > "$profile_path.tmp"
        mv -f "$profile_path.tmp" "$profile_path"
      )
    else
      echo "Warning : /run/secrets/homelab_local_domain unreadable, opencode-lan.json was not updated." >&2
    fi
  '';
}

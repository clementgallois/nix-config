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
        --profile opencode-lan \
        -- "${pkgs.opencode}/bin/opencode" --standalone "$@"
    '';
  };

  profileBase = pkgs.writeText "opencode-lan-base.json" (
    builtins.toJSON {
      extends = [ "default" ];
      groups.include = [
        "nix_runtime"
        "git_config"
        "unlink_protection"
        {
          name = "linux_sysfs_read";
          when = "linux";
        }
        # Keep only the runtimes you use in your projects
        #   "node_runtime"
        #   "rust_runtime"
        #   "python_runtime"
      ];
      # Required on Linux Landlock V4+ for OpenCode v2 --standalone binding to 127.0.0.1:0
      # linux.isolate = {
      #   network = true;
      #   loopback = true;
      # };
      # block most stuff
      linux = {
        af_unix_mediation = "pathname";
        isolate = {
          network = true;
          loopback = true;
          ipc = true;
          uts = true;
          mounts = true;
        };
      };
      environment.set_vars = {
        TMPDIR = "${config.xdg.cacheHome}/opencode/tmp";
        BUN_TMPDIR = "${config.xdg.cacheHome}/opencode/tmp";
      };
      workdir = {
        access = "readwrite";
      };
      filesystem = {
        read = [
          "${config.xdg.configHome}/opencode"
          # skills and plugin installed manually with nono pull nolabs-ai/opencode
          # TODO maybe declarative config for those files
          "${config.xdg.configHome}/nono/packages/nolabs-ai/opencode"
        ];
        allow = [
          "${config.xdg.dataHome}/opencode"
          "${config.xdg.dataHome}/opentui"
          "${config.xdg.stateHome}/opencode"
          "${config.xdg.cacheHome}/opencode"
        ];
        suppress_save_prompt = [
          "${config.home.homeDirectory}"
          "/run"
          "/nix/var/nix/daemon-socket"
        ];
      };
      rollback = {
        exclude_patterns = [
          "node_modules"
          ".next"
          "__pycache__"
          "target"
          ".opencode"
          "${config.xdg.dataHome}/opencode"
          "${config.xdg.dataHome}/opentui"
          "${config.xdg.stateHome}/opencode"
          "${config.xdg.cacheHome}/opencode"
        ];
        exclude_globs = [ "*.tmp.[0-9]*.[0-9]*" ];
      };
      network = {
        # invalid domain, otherwise no whitelist is activated
        allow_domain = [ "proxy-deny-all.invalid" ];
        credentials = [ "litellm" ];
        custom_credentials.litellm = {
          upstream = ""; # injected out-of-store by home.activation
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
      small_model = "litellm/small_model";
      provider.litellm = {
        npm = "@ai-sdk/openai-compatible";
        options = {
          # nono injects LITELLM_BASE_URL (local reverse proxy) and a phantom token for LITELLM_API_KEY
          baseURL = "{env:LITELLM_BASE_URL}/v1";
          apiKey = "{env:LITELLM_API_KEY}";
        };
        models = {
          auto-router = {
            name = "Litellm Auto Router";
            # Required on a custom provider to send images/screenshots
            modalities = {
              input = [
                "text"
                "image"
              ];
              output = [ "text" ];
            };
            # Intentional 200k cap (even though Gemini supports 1M) to trigger compaction early
            limit = {
              context = 200000;
              output = 65536;
            };
          };
          "small_model" = {
            name = "Small models configured in Litellm for basic task";
            limit = {
              context = 1000000;
              output = 65536;
            };
          };
        };
      };
    };
  };

  xdg.configFile."opencode/AGENTS.md".text = ''
    You are running inside a Linux OS-level sandbox (nono / Landlock) managed declaratively via NixOS.
    - Only the current project working directory is writable, and outbound network access is blocked at the kernel level.
    - For confirmed sandbox denials (`Permission denied`, `EACCES`, `Network unreachable`, `403`), do not retry in a loop or attempt `chmod`/workarounds.
    - Never draft profiles in `profile-drafts` or suggest `nono profile promote`; simply report the blocked path so I can update my NixOS config.

    Personal preferences:
    - Always converse and write explanations in French unless explicitly asked otherwise.
    - Write all code elements exclusively in English (identifiers, comments, docstrings, and commit messages).
    - Keep diffs minimal and avoid unrequested edits, but briefly mention any worthwhile refactoring or flaw you spot so I can approve it first.
    - For ambiguous or non-trivial multi-file tasks with trade-offs, briefly state your plan and ask before editing.
    - Never claim a change works without verification: run only fast local, offline checks allowed by the sandbox (e.g., `git diff`, available linters); skip commands requiring network, root, or external daemons and state what remains for me to verify.
  '';

  home.activation.nonoOpencodeProfile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p \
      "${config.xdg.dataHome}/opencode" \
      "${config.xdg.dataHome}/opentui" \
      "${config.xdg.stateHome}/opencode" \
      "${config.xdg.cacheHome}/opencode/tmp"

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
      echo "Warning: /run/secrets/homelab_local_domain is unreadable, opencode-lan.json was not updated." >&2
    fi
  '';
}

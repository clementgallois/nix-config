{ pkgs, ... }:

{
  home.packages = [ pkgs.nono ];

  programs.opencode = {
    enable = true;
    settings = {
      autoshare = false;
      autoupdate = false;
      model = "litellm/auto-router";
      small_model = "litellm/auto-router";
      provider.litellm = {
        npm = "@ai-sdk/openai-compatible";
        options = {
          baseURL = "http://ai-lab.lan:4000/v1";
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
    filesystem.read = [
      "/nix/store"
      "/run/current-system"
      "$HOME/.gitconfig"
    ];
    network.allow_domain = [ "ai-lab.lan:4000" ];
  };

  # Optionnel : si tu veux garder l'accès non sandboxé ponctuellement, `command opencode` contourne l'alias
  programs.zsh.shellAliases.opencode = "nono run --rollback --allow-cwd --profile opencode-lan -- opencode --standalone";
}

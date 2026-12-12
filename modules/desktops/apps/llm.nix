{
  config,
  inputs,
  ...
}: {
  flake.nixosModules.llm = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      claude-code
      lmstudio
    ];
    home-manager.users.gradyb.imports = [
      config.flake.homeModules.llm
    ];
  };
  flake.homeModules.llm = {pkgs, ...}: {
    programs.pi-coding-agent = {
      enable = true;
      models = {
        providers = {
          ollama = {
            api = "openai-completions";
            apiKey = "lmstudio";
            baseUrl = "http://localhost:1234/v1";
            models = [
              {
                id = "gpt-oss-20B";
                contextWindow = 131072;
              }
            ];
          };
        };
      };
    };
  };
}

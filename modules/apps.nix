{ pkgs, ... }:
{
  programs._1password-gui.enable = true;

  environment.systemPackages = with pkgs; [
    obsidian
    claude-code
    slacky           # Slack for ARM Linux (unofficial wrapper around the web app)
    tidal-hifi       # Tidal (unofficial wrapper around the web app)
  ];

  # Notion and Figma have no ARM Linux app: use them in the browser.
  programs.firefox = {
    enable = true;
    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      ExtensionSettings =
        let ext = slug: {
          installation_mode = "normal_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
        };
        in {
          "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = ext "vimium-ff";
          "{d634138d-c276-4fc8-924b-40a0ea21d284}" = ext "1password-x-password-manager";
          "uBlock0@raymondhill.net" = ext "ublock-origin";
        };
    };
  };
}

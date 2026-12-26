{
  description = "Abyss theme & Spotlight banner for Jellyfin Web";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    supportedSystems = ["x86_64-linux" "aarch64-linux"];
    forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
  in {
    overlays.default = final: prev: {
      jellyfin-web = prev.jellyfin-web.overrideAttrs (oldAttrs: {
        installPhase =
          (oldAttrs.installPhase or "")
          + ''
            mkdir -p $out/share/jellyfin-web/ui
            cp ${./abyss.css} $out/share/jellyfin-web/ui/abyss.css
            cp ${./spotlight.html} $out/share/jellyfin-web/ui/spotlight.html
            cp ${./spotlight.css} $out/share/jellyfin-web/ui/spotlight.css
            cp ${./spotlight-loader.js} $out/share/jellyfin-web/ui/spotlight-loader.js

            substituteInPlace $out/share/jellyfin-web/index.html \
              --replace-fail '</head>' '<link rel="stylesheet" href="ui/abyss.css"></head>' \
              --replace-fail '</body>' '<script src="ui/spotlight-loader.js" data-abyss-spotlight></script></body>'
          '';
      });
    };

    packages = forAllSystems (
      system: let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [self.overlays.default];
        };
      in {
        jellyfin-web = pkgs.jellyfin-web;
        default = pkgs.jellyfin-web;
      }
    );
  };
}

{
  description = "Declarative Abyss theme & Spotlight banner for Jellyfin Web";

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
      jellyfin-web = prev.runCommand "jellyfin-web-abyss" {} ''
        mkdir -p $out/share/jellyfin-web/ui
        cp -rs ${prev.jellyfin-web}/share/jellyfin-web/* $out/share/jellyfin-web/
        chmod -R u+w $out/share/jellyfin-web

        cp ${./abyss.css} $out/share/jellyfin-web/ui/abyss.css
        cp ${./abyss-lite.css} $out/share/jellyfin-web/ui/abyss-lite.css
        cp ${./spotlight.html} $out/share/jellyfin-web/ui/spotlight.html
        cp ${./spotlight.css} $out/share/jellyfin-web/ui/spotlight.css
        cp ${./spotlight-loader.js} $out/share/jellyfin-web/ui/spotlight-loader.js
        chmod u+w $out/share/jellyfin-web/ui/spotlight-loader.js

        # Pre-seed Dark theme & Backdrops in localStorage for fresh/ephemeral sessions (like Mullvad Browser)
        cat >> $out/share/jellyfin-web/ui/spotlight-loader.js << 'EOF'

        (function() {
          try {
            document.documentElement.setAttribute('data-theme', 'dark');
            for (var i = 0; i < localStorage.length; i++) {
              var k = localStorage.key(i);
              if (k && k.endsWith('-appTheme')) localStorage.setItem(k, 'dark');
              if (k && k.endsWith('-dashboardTheme')) localStorage.setItem(k, 'dark');
              if (k && k.endsWith('-enableBackdrops')) localStorage.setItem(k, 'true');
            }
          } catch (e) {}
        })();
        EOF

        # Replace index.html symlink with an actual writable copy before patching
        rm -f $out/share/jellyfin-web/index.html
        cp ${prev.jellyfin-web}/share/jellyfin-web/index.html $out/share/jellyfin-web/index.html
        chmod u+w $out/share/jellyfin-web/index.html

        substituteInPlace $out/share/jellyfin-web/index.html \
          --replace-fail '</body>' '<script src="ui/spotlight-loader.js" data-abyss-spotlight></script></body>'
      '';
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

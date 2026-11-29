{
  description = "A friendly network application protocol multitool";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        ndog = pkgs.buildGoModule {
          pname = "ndog";
          version = self.shortRev or self.dirtyShortRev or "dev";
          src = self;
          vendorHash = "sha256-OLV3rAtd/4TrUwoe2yD2GyrXPwsJQRDWJKWAswV1PaU=";

          ldflags = [
            "-X github.com/isobit/ndog/internal/version.Version=${self.shortRev or self.dirtyShortRev or "dev"}"
          ];

          meta = {
            description = "A friendly network application protocol multitool";
            homepage = "https://github.com/isobit/ndog";
            mainProgram = "ndog";
          };
        };
        default = ndog;
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          # needed for delve
          hardeningDisable = [ "fortify" ];
          nativeBuildInputs = with pkgs; [
            delve
            git
            gnumake
            go
            golangci-lint
          ];
        };
      });
    };
}

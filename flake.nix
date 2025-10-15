{
  description = "Zig development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    treefmt-nix.url = "github:numtide/treefmt-nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      treefmt-nix,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        treefmtEval = treefmt-nix.lib.evalModule pkgs {
          projectRootFile = "flake.nix";
          programs.nixfmt.enable = true;
          programs.zig.enable = true;
        };

        zig = pkgs.stdenv.mkDerivation rec {
          pname = "zig";
          version = "0.15.2";

          src = pkgs.fetchurl {
            url = "https://ziglang.org/download/${version}/zig-x86_64-linux-${version}.tar.xz";
            sha256 = "sha256-AqonDxg9onbltZILHaxEpj8aSeVQUOveOuzJ64L5Mjk=";
          };

          dontConfigure = true;
          dontBuild = true;
          dontStrip = true;

          installPhase = ''
            runHook preInstall
            mkdir -p $out
            cp -r ./* $out/
            runHook postInstall
          '';

          postInstall = ''
            mkdir -p $out/bin
            ln -s $out/zig $out/bin/zig
          '';
        };
      in
      {
        formatter = treefmtEval.config.build.wrapper;

        devShells.default = pkgs.mkShell {
          buildInputs = [
            zig
            pkgs.zls
            treefmtEval.config.build.wrapper
          ];

          shellHook = ''
            echo "Zig development environment loaded"
            echo "Zig version: $(zig version)"
            echo "ZLS (Zig Language Server) available"
            echo "Formatter available: run 'nix fmt' or 'treefmt'"
          '';
        };
      }
    );
}

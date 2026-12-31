{
  description = "OQQO adapter checks";
  inputs = {
    ifrl.url = "github:heartpunk/ifrl/e976728d8d315092bd9ada34cb7f0c70639ba284";
    nixpkgs.follows = "ifrl/nixpkgs";
    ayxg = {
      url = "github:heartpunk/ayxg/7ccb93217f972c4c59b5929ded85b0312d9e4d87";
      flake = false;
    };
  };

  outputs = { nixpkgs, ayxg, ifrl, ... }: {
    devShells = nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" ] (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [
            ifrl.overlays.cosmic-ray
            (ifrl.lib.lean4-nix.readToolchainFile {
              toolchain = ifrl.outPath + "/lean-toolchain";
              binary = true;
            })
          ];
        };
        python = pkgs.python312.withPackages (ps: [ ps.coverage ps.cosmic-ray ]);
        bazel = import (ifrl.outPath + "/nix/bazel.nix") { inherit pkgs; };
      in {
        lean = pkgs.mkShell {
          packages = [ bazel pkgs.git pkgs.lean pkgs.python312 ];
          OQQO_IFRL_SRC = ifrl.outPath;
          OQQO_AYXG_SRC = ayxg.outPath;
        };
        default = pkgs.mkShellNoCC {
          packages = [ python pkgs.git pkgs.ruff ];
          PYTHONPATH = "${ayxg}/python";
        };
      });
  };
}

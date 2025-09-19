{
  description = "Nostr MLS Zig development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
        toolchain = with pkgs; [
          zig
          cargo
          rustc
          pkg-config
        ];
      in {
        devShells.default = pkgs.mkShell {
          packages = toolchain;
          CARGO_TARGET_DIR = "vendor/openmls-ffi/target";
          ZIG_LOCAL_CACHE_DIR = ".zig-cache";
          CARGO_HOME = ".cargo";
        };
      });
}

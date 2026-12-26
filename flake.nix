{
  description = "coast";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    inputs:
    inputs.flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = inputs.nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default =
          with pkgs;
          mkShell {
            buildInputs = [
              zola
              lefthook
              gitleaks
            ];
            shellHook = ''
              # Only in the root of this repository, not where the shell is entered from
              if [ -f lefthook.yml ] && [ -e .git ]; then
                lefthook install >&2
              fi
            '';
          };
      }
    );
}

{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in
    {
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = with pkgs; [
          go
          gopls
        ];

        # A GOROOT exported by the user's shell would load another version's tools
        GOROOT = "${pkgs.go}/share/go";
      };
    };
}

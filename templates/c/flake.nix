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
          clang-tools
          cmake
          ninja
          gdb
        ];

        # clangd reads compile_commands.json to find include paths
        CMAKE_EXPORT_COMPILE_COMMANDS = 1;
      };
    };
}

{
  description = "A flake for adding tags to generations, compatible with Home Manager";

  outputs =
    { self, ... }:
    let
      modules = import ./module.nix;
    in
    {
      nixosModules.boot-tags = modules;
      nixosModules.default = self.nixosModules.boot-tags;

      # homeManagerModules.boot-tags = modules.homeManagerModule;
      # homeManagerModules.default = self.homeManagerModules.boot-tags;
    };
}

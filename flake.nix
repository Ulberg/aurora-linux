{
  description = "aurora-linux: my NixOS setup on Apple Silicon (Aurora) with Home Manager";

  inputs = {
    # Exact commits, moved only by `update`, which waits until they are 30 days old.
    aurora.url = "github:aurora-silicon/nixos-aurora/199800e9fba9b277add7109f0f001e3568a2aaf1";
    home-manager = {
      url = "github:nix-community/home-manager/3b8140d21fa0a70b1b38c2ed29853dfe686234a6";
      inputs.nixpkgs.follows = "aurora/nixpkgs"; # one nixpkgs: the one Aurora tests and caches
    };
  };

  outputs = { self, aurora, home-manager, ... }:
    let
      user = "endreulberg";
      inherit (aurora.inputs) nixpkgs apple-silicon;

      # A Mac running Aurora. Everything Aurora-specific stays in here.
      mkHost = name: nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        specialArgs = { inherit user; };
        modules = [
          apple-silicon.nixosModules.default
          aurora.nixosModules.default
          aurora.nixosModules.image
          aurora.nixosModules.installed
          {
            nixpkgs.overlays = [ apple-silicon.overlays.default aurora.overlays.default ];
            nix.registry.nixpkgs.flake = nixpkgs.lib.mkDefault nixpkgs;
            networking.hostName = name; # rebuild uses this to know which Mac it is on
            aurora.update.flake = "/home/${user}/aurora-linux#${name}";
          }
          ./hosts/${name}
        ];
      };

      # My home folder. Kept separate from NixOS on purpose, so it never touches
      # the user account: that account's password also unlocks the disk.
      mkHome = name: home-manager.lib.homeManagerConfiguration {
        inherit (self.nixosConfigurations.${name}) pkgs;
        extraSpecialArgs = { inherit user; host = name; };
        modules = [ ./home ];
      };
    in
    {
      # `rebuild` applies the system and the home folder of the Mac it runs on.
      nixosConfigurations = {
        neo = mkHost "neo";
        mini = mkHost "mini";
      };
      homeConfigurations = {
        "${user}@neo" = mkHome "neo";
        "${user}@mini" = mkHome "mini";
      };
    };
}

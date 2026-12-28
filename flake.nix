{
  description = "aurora-linux: my NixOS setup on Apple Silicon (Aurora) with Home Manager";

  inputs = {
    # Exact commits, moved only by `update`, which waits until they are 30 days old.
    aurora.url = "github:aurora-silicon/nixos-aurora/199800e9fba9b277add7109f0f001e3568a2aaf1";
    # The Mini's own Aurora: its installer was newer than the version above, which
    # cannot read the machine.nix it wrote. `update` moves both, and they meet once
    # they are on the same commit.
    aurora-mini.url = "github:aurora-silicon/nixos-aurora/13a5b03e770e3bd51beb3c3919c21cd64a90f99b";
    home-manager = {
      url = "github:nix-community/home-manager/3b8140d21fa0a70b1b38c2ed29853dfe686234a6";
      inputs.nixpkgs.follows = "aurora/nixpkgs"; # one nixpkgs: the one Aurora tests and caches
    };
  };

  outputs = { self, aurora, aurora-mini, home-manager, ... }:
    let
      user = "endreulberg";

      # Every Mac, and the Aurora version it runs. What is special to it is in hosts/<name>.
      hosts = {
        neo = aurora;
        mini = aurora-mini;
      };

      # A Mac running Aurora. Everything Aurora-specific stays in here.
      mkHost = name: aurora: let inherit (aurora.inputs) nixpkgs apple-silicon; in nixpkgs.lib.nixosSystem {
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
      mkHome = name: _: home-manager.lib.homeManagerConfiguration {
        inherit (self.nixosConfigurations.${name}) pkgs;
        extraSpecialArgs = { inherit user; host = name; };
        modules = [ ./home ];
      };
    in
    {
      # `rebuild` applies the system and the home folder of the Mac it runs on.
      nixosConfigurations = builtins.mapAttrs mkHost hosts;
      homeConfigurations = aurora.inputs.nixpkgs.lib.mapAttrs'
        (name: version: { name = "${user}@${name}"; value = mkHome name version; }) hosts;
    };
}

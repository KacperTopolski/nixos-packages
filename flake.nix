{
  inputs = {
    nixpkgs.url = "nixpkgs";
  };

  outputs = { self, nixpkgs }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    vte-ctrl-c-patch = import ./gnome-terminal { inherit pkgs; };
  in {
    packages.${system} = {
      mcaselector = pkgs.callPackage ./mcaselector { };
      gnome-terminal = vte-ctrl-c-patch.gnome-terminal;
    };

    overlays = {
      vte-overlay = vte-ctrl-c-patch.vte-overlay;
    };
  };
}

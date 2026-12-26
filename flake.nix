{
	description = "ashley/itsyunaya personal nixos config flake";

	# i eated the inputs :)
	# (managed with tack now, check .tack/ dir)

	outputs = { self }: let
		inputs = import ./.tack;

		alejandra-overlay = _: prev: {
			alejandra = inputs.alejandra.packages.${prev.stdenv.hostPlatform.system}.default.overrideAttrs (_: {
				doCheck = false;
			});
		};

		mkHost = { system, modules, overlays ? [] }: let
			sysFn = if system == "aarch64-darwin"
			then inputs.nix-darwin.lib.darwinSystem
			else inputs.nixpkgs.lib.nixosSystem;

			pkgs = import inputs.nixpkgs { inherit system overlays; };
			wrappers = import ./modules/wrappers { inherit pkgs inputs; };
			fnLib = import ./lib/default.nix { inherit self pkgs; };

			inherit (pkgs.lib) optional;
			inherit (pkgs.stdenv.hostPlatform) isDarwin;
		in
			sysFn {
				inherit system;
				modules = modules
				++ [ { nixpkgs.overlays = overlays ++ [ alejandra-overlay ]; } ]
				++ (optional isDarwin (fnLib.recImport ./modules/macOS));
				specialArgs = { inherit fnLib self inputs wrappers; };
			};

		systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
		forAllSystems = f: inputs.nixpkgs.lib.genAttrs systems f;
		pkgsFor = system:
			import inputs.nixpkgs {
				inherit system;
				overlays = [ alejandra-overlay ];
			};
	in {
		nixosConfigurations = {
			"juno" = mkHost {
				system = "x86_64-linux";

				overlays = [];

				modules = [
					./hosts/juno

					inputs.ncro.nixosModules.default
					inputs.nixos-core.nixosModules.default
					inputs.spicetify-nix.nixosModules.spicetify
					(import "${inputs.mango-src}/nix/nixos-modules.nix" self)
				];
			};

			"callisto" = mkHost {
				system = "x86_64-linux";

				modules = [
					./hosts/callisto/configuration.nix

					inputs.agenix.nixosModules.default
					inputs.circus.nixosModules.default
					inputs.glorp.nixosModules.default
					inputs.tranquil-pds.nixosModules.default
				];
			};

			"ceres" = mkHost {
				system = "aarch64-linux";

				modules = [
					./hosts/ceres/configuration.nix
					./hosts/ceres/hardware-configuration.nix
				];
			};
		};

		darwinConfigurations."ashleys-macbook-pro" = mkHost {
			system = "aarch64-darwin";

			overlays = [];

			modules = [
				./hosts/ashleys-macbook-pro/configuration.nix

				inputs.spicetify-nix.darwinModules.spicetify
			];
		};

		packages = forAllSystems (system: let
			pkgs = pkgsFor system;
		in {
			lc = pkgs.callPackage ./packages/lc {};
			microshot = pkgs.callPackage ./packages/microshot {};
		});

		formatter = forAllSystems (
			system: let
				pkgs = pkgsFor system;
			in
				pkgs.writeShellApplication {
					name = "fmt";
					runtimeInputs = [ pkgs.alejandra ];
					text = ''alejandra --config-as-str='indentation = "Tabs"; space_around_brackets = true' "$@"'';
				}
		);
	};
}

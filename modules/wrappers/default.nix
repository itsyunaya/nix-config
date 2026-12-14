{ pkgs, inputs }: let
	inherit (inputs.adios) adios;
	adios-wrappers = import inputs.adios-wrappers { inherit adios; };

	root = {
		modules = adios.lib.inject [
			adios-wrappers

			# some modules like less, bat and fish partially adapted from https://github.com/llakala/nixos
			(adios.lib.importModules { directory = ./.; })
			{
				nixpkgs.options.pkgs.default = pkgs;
				self.options.sysInputs.default = inputs;
			}
		];
	};
in
	# add drv for every wrapper which lets you shorthand call it,
	# useful for when no extra values need to be passed to the module
	builtins.mapAttrs (_: wrapper: wrapper // { drv = wrapper {}; }) (adios.eval root).modules

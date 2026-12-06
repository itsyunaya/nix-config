{ promise, ... }: {
	inputs = {
		mkWrapper.from = { parent }: parent.mkWrapper;
		nixpkgs.from = { parent }: parent.nixpkgs;
		self.from = { parent }: parent.self;
	};

	inputs.mkWrapper.options = promise ({ inputs }: let
		inherit (inputs.self.sysInputs.rmpc) packages;
		inherit (inputs.nixpkgs.pkgs.stdenv.hostPlatform) system;
		inherit (inputs.nixpkgs.lib) makeBinPath;
		inherit (inputs.nixpkgs) pkgs;
	in {
		package = packages.${system}.rmpcd;

		symlinks = {
			"$out/rmpcd/init.lua" = ./init.lua;
		};

		# needed for notify_err() in the lua script
		wrapperArgs = ''
			--prefix PATH : ${makeBinPath [ pkgs.libnotify ]}
		'';

		environment = {
			XDG_CONFIG_HOME = "$out";
		};
	});

	result = promise ({ results }: results.mkWrapper);
}

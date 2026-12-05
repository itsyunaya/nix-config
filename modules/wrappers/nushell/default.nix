{ promise, ... }: {
	inputs = {
		nixpkgs.from = { parent }: parent.nixpkgs;
	};

	options = {
		shellInit.mutators = [ "/keychain" "/yazi" ];
		sourceFiles.default = [ ./config.nu ];
		extraPackages.default = promise ({ inputs }: [ inputs.nixpkgs.pkgs.carapace ]);
	};
}

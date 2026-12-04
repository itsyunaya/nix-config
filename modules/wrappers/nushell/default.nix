{ promise, ... }: {
	inputs = {
		nixpkgs.from = { parent }: parent.nixpkgs;
	};

	options = {
		# TODO:reenable keychain once my pr has been accepted
		shellInit.mutators = [ /*"/keychain"*/ "/yazi" ];
		sourceFiles.default = [ ./config.nu ];
		extraPackages.default = promise ({ inputs }: [ inputs.nixpkgs.pkgs.carapace ]);
	};
}

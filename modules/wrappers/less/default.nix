{ promise, ... }: {
	options = {
		configFile.default = ./lesskey;
	};

	mutations."/git".settings = promise ({ inputs, result }: let
		inherit (inputs.nixpkgs) lib;
	in {
		core.pager = lib.getExe result;
	});
}

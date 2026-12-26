{ fnLib, pkgs, self, wrappers, ... }: let
	inherit (pkgs.stdenv.hostPlatform) system;
	inherit (self.packages.${system}) lc;
	inherit (fnLib) mapWrappers;

	vesktop = pkgs.vesktop.override {
		withTTS = false;
		withMiddleClickScroll = true;
	};
in {
	environment.systemPackages = builtins.attrValues {
		inherit lc vesktop;

		inherit
			(pkgs)
			alejandra
			jq
			musicpresence
			tangled-cli
			;
	}
	++ (mapWrappers wrappers [
		"eza"
		"fd"
		"less"
		"nh"
		"ripgrep"
		"yazi"
	]);
}

{ config, lib, pkgs, ... }: let
	cfg = config.programs.nushell;
in {
	options.programs.nushell = {
		enable = lib.mkEnableOption "nushell";
		package = lib.mkPackageOption pkgs "nushell" {};
	};

	config = lib.mkIf cfg.enable {
		environment.systemPackages = [ cfg.package ];
		environment.pathsToLink = [ "/share/nushell" ];
	};
}

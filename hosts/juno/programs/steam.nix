{ config, lib, pkgs, ... }: let
	# there is no var expansion in tmpfiles
	dataHomeTmpfiles = lib.replaceStrings
	[ "$HOME" "\${HOME}" ]
	[ "%h" "%h" ]
	config.environment.variables.XDG_DATA_HOME;
in {
	programs.steam = {
		enable = true;
		# we trick steam into believing that $HOME is where it's actually not,
		# so my real home doesn't get filled with random slop steam places there !!
		# adapted from https://github.com/saygo-png/nixos/blob/main/modules/xdgDirsEnforcement.nix
		package = pkgs.steam.override {
			# bwrap stands for bunger 🍔 wrap
			extraBwrapArgs = [
				"--bind $XDG_DATA_HOME/steam-home $HOME"
				"--bind $HOME/Documents/Games $HOME/Documents/Games"
			]
			++ map (dir: "--ro-bind-try $HOME/${dir} $HOME/${dir}") [
				".config/dconf"
				".config/fontconfig"
				".config/gtk-2.0"
				".config/gtk-3.0"
				".config/gtk-4.0"
				".local/share/icons"
			]
			++ [
				"--unsetenv XDG_CACHE_HOME"
				"--unsetenv XDG_CONFIG_HOME"
				"--unsetenv XDG_DATA_HOME"
				"--unsetenv XDG_STATE_HOME"
			];
		};
	};

	# if we don't have the directory created, steam will cry and explode on launch :(
	systemd.user.tmpfiles.rules = [
		"d ${dataHomeTmpfiles}/steam-home 0700 - - -"
	];
}

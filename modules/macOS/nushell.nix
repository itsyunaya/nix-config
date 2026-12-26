# did you know: nix-darwin has like zero nushell support 
# so i have to vendor all of this stuff myself
{ config, lib, pkgs, ... }: let
	cfg = config.programs.nushell;
	nuWrapper = pkgs.writeShellScript "nu" ''
		if [ -z "''${__NIX_DARWIN_SET_ENVIRONMENT_DONE:-}" ]; then
			_prev_path="$PATH"
			_prev_xdg_data_dirs="''${XDG_DATA_DIRS:-}"
			. "${config.system.build.setEnvironment}"
			PATH="$PATH''${_prev_path:+:$_prev_path}"
			if [ -n "$_prev_xdg_data_dirs" ]; then
				XDG_DATA_DIRS="$XDG_DATA_DIRS:$_prev_xdg_data_dirs"
			fi
			export PATH XDG_DATA_DIRS
			unset _prev_path _prev_xdg_data_dirs
		fi
		exec "${cfg.package}/bin/nu" "$@"
	'';
	wrappedPackage = pkgs.symlinkJoin {
		name = "${cfg.package.name}";
		paths = [ cfg.package ];
		postBuild = ''
			rm "$out/bin/nu"
			ln -s ${nuWrapper} "$out/bin/nu"
		'';
		meta = cfg.package.meta or {};
	};
in {
	options.programs.nushell = {
		enable = lib.mkEnableOption "nushell";
		package = lib.mkPackageOption pkgs "nushell" {};
		interactiveShellInit = lib.mkOption {
			type = lib.types.lines;
			default = "";
			description = ''
				Shell script code called during interactive nushell initialisation.

				It is installed as a vendor autoload script, so it runs after the
				user's `config.nu` and before their own autoload directories.
			'';
		};
	};

	config = lib.mkIf cfg.enable {
		environment.systemPackages = [ wrappedPackage ]
		++ lib.optional (cfg.interactiveShellInit != "") (
			pkgs.writeTextDir "share/nushell/vendor/autoload/60-nixos-interactive-shell-init.nu" cfg.interactiveShellInit
		);

		environment.pathsToLink = [ "/share/nushell" ];
	};
}

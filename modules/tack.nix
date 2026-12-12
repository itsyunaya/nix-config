{ pkgs, ... }: let
	# tack's nushell completions are broken and spam warnings in my shell when i use them :(
	tack' = pkgs.symlinkJoin {
		name = "tack";
		paths = [ pkgs.tack ];
		meta = pkgs.tack.meta or [];
		postBuild = ''
			f=$out/share/nushell/vendor/autoload/tack.nu
			cp --remove-destination "$(readlink -f "$f")" "$f"
			chmod u+w "$f"

			substituteInPlace "$f" \
				--replace-fail '{|spans|' '{|place| let spans = $place.command;'
		'';
	};
in {
	programs.tack = {
		enable = true;
		package = tack';
	};
}

{ promise, ... }: {
	options = {
		settingsFile.default = ./yazi.toml;
		initLuaFile.default = ./init.lua;

		plugins.default = promise ({ inputs }: import ./plugins.nix { inherit inputs; });
	};

	mutations."/fish".interactiveShellInit = ''
		function y
			set tmp (mktemp -t "yazi-cwd.XXXXXX")
			command yazi $argv --cwd-file="$tmp"
			if read -z cwd < "$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
				builtin cd -- "$cwd"
			end
			command rm -f -- "$tmp"
		end
	'';

	mutations."/nushell".shellInit = ''
		def --env y [...args] {
			let tmp = (mktemp -t "yazi-cwd.XXXXXX")
			^yazi ...$args --cwd-file $tmp
			let cwd = (open $tmp)
			if $cwd != $env.PWD and ($cwd | path exists) {
				cd $cwd
			}
			rm -fp $tmp
		}
	'';
}

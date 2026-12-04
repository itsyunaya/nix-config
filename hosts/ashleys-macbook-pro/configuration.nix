{ pkgs, self, ... }: let
	username = "ashley";
in {
	users = {
		knownUsers = [ username ];
		users.${username} = {
			home = "/Users/${username}";
			shell = pkgs.nushell;
			uid = 501;
		};
	};

	imports = [
		./nushell.nix
		./programs.nix
		./tack.nix
		"${self}/modules/"
		"${self}/modules/spicetify"
	];

	environment = {
		variables = {
			"PATH" = "$PATH:$HOME/.local/bin";
			"EDITOR" = "nvim";
		};
	};

	system.stateVersion = 7;
}

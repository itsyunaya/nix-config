{ pkgs, ... }: {
	# ~15mb of deps that i don't need
	nixpkgs.overlays = [
		(final: prev: {
			qt6Packages = prev.qt6Packages.overrideScope (qfinal: qprev: {
				fcitx5-with-addons = qprev.fcitx5-with-addons.override {
					withConfigtool = false;
				};
			});
		})
	];

	i18n.inputMethod = {
		enable = true;
		type = "fcitx5";
		fcitx5 = {
			# we do not use the config from ~/.config
			ignoreUserConfig = true;
			waylandFrontend = true;
			addons = [
				pkgs.fcitx5-mozc
				pkgs.fcitx5-gtk
				pkgs.fcitx5-fluent
			];

			settings = {
				inputMethod = {
					GroupOrder."0" = "Default";

					"Groups/0" = {
						Name = "Default";
						"Default Layout" = "us";
						DefaultIM = "keyboard-us";
					};

					"Groups/0/Items/0".Name = "keyboard-us";
					"Groups/0/Items/1".Name = "keyboard-de";
					"Groups/0/Items/2".Name = "mozc";
				};

				globalOptions = {
					"Hotkey/AltTriggerKeys" = {};
					"Hotkey/EnumerateGroupForwardKeys" = {};
					"Hotkey/EnumerateGroupBackwardKeys" = {};
					"Hotkey/PrevPage" = {};
					"Hotkey/NextPage" = {};
					"Hotkey/PrevCandidate" = {};
					"Hotkey/NextCandidate" = {};
					"Hotkey/TogglePreedit" = {};

					"Hotkey/TriggerKeys" = {
						"0" = "Super+space";
						"1" = "Zenkaku_Hankaku";
						"2" = "Hangul";
					};
				};

				addons = {
					classicui.globalSection = {
						Theme = "FluentDark";
					};

					clipboard.globalSection = {
						TriggerKey = "";
						PastePrimaryKey = "";
						"Number of entries" = 5;
						IgnorePasswordFromPasswordManager = "False";
						ShowPassword = "False";
						ClearPasswordAfter = 30;
					};

					quickphrase.globalSection = {
						TriggerKey = "";
						"Choose Modifier" = "None";
						Spell = "True";
						FallbackSpellLanguage = "en";
					};
				};
			};
		};
	};
}

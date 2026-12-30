{ lib, pkgs, ... }: {
	fonts = {
		packages = builtins.attrValues {
			inherit
				(pkgs)
				noto-fonts
				noto-fonts-cjk-sans
				noto-fonts-cjk-serif
				liberation_ttf
				noto-fonts-color-emoji
				twemoji-color-font
				monocraft
				;

			inherit (pkgs.nerd-fonts) jetbrains-mono;
		};

		fontconfig.defaultFonts = {
			sansSerif = [ "Noto Sans" "Noto Sans CJK JP" ];
			serif = [ "Noto Serif" "Noto Serif CJK JP" ];
			emoji = [ "Noto Color Emoji" "Twitter Color Emoji" ];
		};
	};

	time.timeZone = "Europe/Berlin";

	i18n = let
		englishLocale = "en_US.UTF-8";
		germanLocale = "de_DE.UTF-8";
	in {
		defaultLocale = englishLocale;
		# these should be kept in sync and genAttrs
		# is cleaner than writing it out imo
		extraLocaleSettings = lib.genAttrs [
			"LC_ADDRESS"
			"LC_IDENTIFICATION"
			"LC_MEASUREMENT"
			"LC_MONETARY"
			"LC_NAME"
			"LC_NUMERIC"
			"LC_PAPER"
			"LC_TELEPHONE"
			"LC_TIME"
		] (_: germanLocale);
	};
}

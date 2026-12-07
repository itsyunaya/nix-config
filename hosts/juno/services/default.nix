{ pkgs, ... }: {
	services = {
		displayManager.ly = {
			enable = true;
			settings = {
				session_log = ".cache/ly-session.log";
			};
		};

		gnome.gnome-keyring.enable = true;
		samba.enable = true;
		udisks2.enable = true;

		tailscale.enable = true;

		# ios compat
		# see https://wiki.nixos.org/wiki/Libimobiledevice#Usage
		usbmuxd = {
			enable = true;
			package = pkgs.usbmuxd2;
		};

		xserver = {
			xkb = {
				layout = "us";
				variant = "";
			};

			videoDrivers = [ "nvidia" ];
		};
	};
}

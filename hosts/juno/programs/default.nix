{ pkgs, wrappers, ... }: {
	programs = {
		fuse.userAllowOther = true;

		gpu-screen-recorder.enable = true;

		gnupg.agent = {
			enable = true;
			enableSSHSupport = true;
			pinentryPackage = pkgs.pinentry-qt;
		};

		mango = {
			enable = true;
			package = wrappers.mango.drv;
		};
	};

	xdg.portal = {
		enable = true;
		wlr = {
			# TODO: fix missing screen capture cmd
			enable = true;
		};
	};
}

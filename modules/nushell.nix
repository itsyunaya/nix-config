{ wrappers, ... }: {
	programs.nushell = {
		enable = true;
		package = wrappers.nushell.drv;
	};
}

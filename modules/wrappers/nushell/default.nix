_: {
	options = {
		# TODO:reenable keychain once my pr has been accepted
		shellInit.mutators = [ /*"/keychain"*/ "/yazi" ];
		sourceFiles.default = [ ./config.nu ];
	};
}

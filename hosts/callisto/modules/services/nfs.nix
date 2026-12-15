{ ... }: {
	services.nfs = {
		server = {
			enable = true;
			exports = ''
				/srv/data 100.64.0.0/10(rw,sync,no_subtree_check)
			'';
		};

		settings.nfsd = {
			vers3 = false;
			vers4 = true;
		};
	};

	networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 2049 ];
}

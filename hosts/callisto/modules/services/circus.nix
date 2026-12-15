{ config, inputs, pkgs, ... }: {
	systemd.services.circus-server.path = [ pkgs.git ];

	services.circus = {
		enable = true;

		server.enable = true;
		evaluator.enable = true;
		queueRunner.enable = true;

		evaluatorPackage = inputs.circus.packages.${pkgs.stdenv.hostPlatform.system}.circus-evaluator.overrideAttrs (_: {
			RUST_MIN_STACK = "35651584";
		});

		settings = {
			server = {
				host = "127.0.0.1";
				port = 9200;

				force_secure_cookies = true;
				rate_limit_rps = 100;
				rate_limit_burst = 20;
			};

			signing = {
				enabled = true;
				key_file = config.age.secrets.circus-cache-key.path;
				public_key = "ci.itsyunaya.app-1:ZHn4JGVRbjhEJea5DjYOfr7wMT4PzP5GyDBrbR3ibJw=";
			};

			evaluator = {
				poll_interval = 300;
				restrict_eval = true;
				# needed for nib
				allowed_uris = [ "git+https://github.com/manic-systems/nixon?ref=refs/heads/nib&rev=22f5f2b773face82684eaedd22f56f493a2d037a&submodules=1" ];
			};
			queue_runner.workers = 8;
			queue_runner.build_timeout = 7200;

			gc.enabled = true;
			gc.max_age_days = 90;

			cache = {
				enabled = true;
				cache_url = "https://ci.itsyunaya.app/nix-cache";
				upstreams = [
					{
						url = "https://cache.nixos.org";
						public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
					}
				];
			};

			logs.log_dir = "/var/lib/circus/logs";
			logs.compress = true;

			declarative = {
				api_keys = [
					{
						name = "admin-key";
						key_file = config.age.secrets.circus-admin-key.path;
						role = "admin";
					}
				];
			};
		};
	};
}

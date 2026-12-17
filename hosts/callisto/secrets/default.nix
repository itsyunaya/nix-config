{
	age = {
		identityPaths = [ "/root/agenix-pq.txt" ];

		secrets = {
			circus-admin-key.file = ./circus_key.age;
			circus-cache-key.file = ./circus_cache_key.age;
			factorio.file = ./factorio.age;
			glorp-db-url.file = ./glorp_db_url.age;
			grafana_secret = {
				file = ./grafana_secret.age;

				owner = "grafana";
				group = "grafana";
				mode = "0400";
			};
			miniflux-creds.file = ./miniflux.age;
			tranquil-secrets.file = ./tranquil_secrets.age;
		};
	};
}

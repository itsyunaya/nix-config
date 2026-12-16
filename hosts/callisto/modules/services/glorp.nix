{ config, ... }: {
	services.glorp = {
		enable = true;

		databaseUrlFilePath = config.age.secrets.glorp-db-url.path;

		settings = {
			global.listen_port = 9030;
		};
	};
}

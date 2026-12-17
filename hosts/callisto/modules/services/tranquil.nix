{ config, ... }: {
	services.tranquil-pds = {
		enable = true;

		database.createLocally = true;

		settings = {
			server = {
				port = 9040;
				hostname = "pds.itsyunaya.app";

				user_handle_domains = [ "pds.itsyunaya.app" ];
				disable_account_verification_gate = true;
				contact_email = "pds@itsyunaya.app";
			};
		};

		environmentFiles = [ config.age.secrets.tranquil-secrets.path ];
	};
}

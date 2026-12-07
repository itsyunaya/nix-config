# the things that are not actually nixos-core related here are there as a fallback,
# so that if we ever stop using it, the bash and perl stuff doesn't come back
{ config, lib, ... }: {
	system = {
		nixos-core.enable = true;
		etc.overlay.enable = !config.system.nixos-core.enable;
	};

	services.userborn = {
		enable = !config.system.nixos-core.enable;
		# this absolutely needs to be set when the etc overlay is enabled
		# else authentication completely breaks
		passwordFilesLocation = if (config.system.etc.overlay.enable == true)
		then lib.mkForce "/var/lib/nixos"
		else "/etc";
	};
}

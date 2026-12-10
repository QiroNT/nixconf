{ den, ... }:
{
  den.hosts.x86_64-linux.dwarrowdelf.class = "external";

  den.homes.x86_64-linux."chino@dwarrowdelf" = { };

  den.aspects."chino@dwarrowdelf" = {
    includes = with den.aspects.chino; [
      profile.base
      profile.personal
    ];

    # this doesn't need to be touched,
    # touching it will definitely break things, so beware
    homeManager.home.stateVersion = "24.05";
  };
}

{
  hostName,
  lib,
  ...
}: {
  imports =
    [
      ./hardware/${hostName}.nix
    ]
    ++ lib.optionals (hostName == "citadele") [
      ./services/twingate.nix
    ];

  networking.hostName = hostName;
}

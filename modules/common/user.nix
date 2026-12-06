{ ... }:

{
  users.users."sadat" = {
    isNormalUser = true;
    description = "Sadat";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };
}

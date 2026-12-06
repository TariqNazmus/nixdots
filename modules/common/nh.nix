{ ... }:

{
  # NOTE (Cosmic Fleet): Assumes user "sadat" and local checkout at /home/sadat/nixdots.
  # For remote-deployed hosts (pulsar/nebula), move this out of common/ or use deploy-rs.
  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep-since 7d --keep 3";
    };
    flake = "/home/sadat/nixdots";
  };
}

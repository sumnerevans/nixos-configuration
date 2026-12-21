{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    # The servers only have a root account. Their names resolve over Tailscale.
    settings."jedha morak".User = "root";

    settings."*" = {
      IdentityFile = "~/.ssh/id_rsa";
      # Add keys to the agent the first time they are used.
      AddKeysToAgent = "yes";
    };
  };

  services.ssh-agent.enable = true;
}

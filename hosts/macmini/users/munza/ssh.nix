# SSH client config, on top of the module's defaults (agent and keychain).
{
  dotfiles.ssh.enable = true;

  # Colima writes its VM's host entry here, for `ssh colima`.
  programs.ssh.includes = [ "~/.config/colima/ssh_config" ];
}

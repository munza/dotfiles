# Colima VM sized for this Mac (10 CPUs, 24 GiB): enough for a few services
# while leaving most memory to macOS.
{
  dotfiles.colima.enable = true;

  services.colima.profiles.default.settings = {
    cpu = 4;
    memory = 8;
  };
}

# NixOS machines with a screen and speakers: sound and printing.
{
  # Real-time priority for audio, used by pipewire.
  security.rtkit.enable = true;

  services = {
    # Enable CUPS to print documents.
    printing.enable = true;

    # Enable sound with pipewire.
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      # jack.enable = true;
    };
  };
}

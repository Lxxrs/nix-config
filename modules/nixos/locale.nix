{
  # Configure console keymap
  # German keyboard on the text console, without dead keys (~ ^ ` type straight away)
  console.keyMap = "de-latin1-nodeadkeys";

  # Select internationalisation properties.
  i18n = {
    # English system language,
    defaultLocale = "en_US.UTF-8";

    # German formats (dates, numbers, paper size ...)
    extraLocaleSettings = {
      LC_ADDRESS = "de_DE.UTF-8";
      LC_IDENTIFICATION = "de_DE.UTF-8";
      LC_MEASUREMENT = "de_DE.UTF-8";
      LC_MONETARY = "de_DE.UTF-8";
      LC_NAME = "de_DE.UTF-8";
      LC_NUMERIC = "de_DE.UTF-8";
      LC_PAPER = "de_DE.UTF-8";
      LC_TELEPHONE = "de_DE.UTF-8";
      LC_TIME = "de_DE.UTF-8";
    };
  };
}

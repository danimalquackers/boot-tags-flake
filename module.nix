{
  config,
  lib,
  ...
}:

let
  # Common configuration option shared between NixOS and Home Manager
  tagOptionSchema = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Custom tags to append to the bootloader generation name.";
  };

  # Remove unprocessable characters from the tag names
  sanitizeTag = tag: builtins.replaceStrings [ "/" ] [ "-" ] tag;

  # Safely check if home-manager is configured to avoid evaluation errors
  hasHM = config ? home-manager && config.home-manager ? users;
  hmUsers = if hasHM then config.home-manager.users else { };

  # Extract tags from every HM user, safely checking if the option exists
  hmTags = lib.flatten (
    lib.mapAttrsToList (
      name: userConfig: if userConfig ? home && userConfig.home ? tags then userConfig.home.tags else [ ]
    ) hmUsers
  );

  # Combine system-level tags and HM tags
  allTags = (config.boot.tags or [ ]) ++ hmTags;
in
{
  # Adds boot.tags for NixOS-level tagging
  options = {
    boot.tags = tagOptionSchema;
  };

  config = {
    # Apply the combined, sanitized tags to the native NixOS option
    system.nixos.tags = map sanitizeTag allTags;

    # Inject the boot.tags option into all Home Manager users
    home-manager.sharedModules = lib.mkIf hasHM [
      {
        options = {
          boot.tags = tagOptionSchema;
        };
      }
    ];
  };
}

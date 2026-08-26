# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options, and in the NixOS manual (`nixos-help`).

{ config, pkgs, lib, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  ####################
  ## Bootloader
  ####################
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Limit how many old generations show up in the boot menu / are kept.
  # Prevents the "why do I have 10 NixOS entries" problem.
  boot.loader.systemd-boot.configurationLimit = 5;

  # Automatically garbage-collect old generations older than 14 days.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Optimize the nix store automatically.
  nix.settings.auto-optimise-store = true;

  ####################
  ## Networking
  ####################
  networking.hostName = "quy"; # CHANGE ME: set your machine's hostname
  networking.networkmanager.enable = true;

  ####################
  ## Time & locale
  ####################
  time.timeZone = "Asia/Ho_Chi_Minh";
  i18n.defaultLocale = "en_US.UTF-8";

  ####################
  ## CPU
  ####################
  # Aspire 7 A715-43G uses AMD Ryzen 5000U series
  hardware.cpu.amd.updateMicrocode = true;

  ####################
  ## Graphics (hybrid AMD iGPU + NVIDIA dGPU)
  ####################
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # needed for Steam/Wine/some 32-bit apps
  };

  services.xserver.videoDrivers = [ "amdgpu" "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true; # helps suspend/resume on laptops
    open = false;                  # RTX 3050/3050 Ti does NOT need the open driver
    nvidiaSettings = true;

    prime = {
     offload.enable = true;
     offload.enableOffloadCmd = true; # lets you run `nvidia-offload <program>`
     amdgpuBusId = "PCI:5:0:0";  # AMD Barcelo iGPU
     nvidiaBusId = "PCI:1:0:0";  # NVIDIA RTX 3050 Mobile
    };
  };



  ####################
  ## Desktop environment
  ####################
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

# 2. Ensure keyring daemon is enabled (if not using full GNOME desktop)
  services.gnome.gnome-keyring.enable = true;
  
  # Keyboard layout
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  ####################
  ## Audio
  ####################
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  ####################
  ## Users
  ####################
  users.users.quy = {
    isNormalUser = true;
    description = "quy";
    extraGroups = [ "networkmanager" "wheel" ];
    # No password declared for this build.
    # Set one later with: sudo passwd quy
   hashedPassword = "$6$SSyyyAme.ylVhLT3$nU.HCh8B1JNQwXk/1EYbkrjcSUrvOcb7i/jJnhlCyP/2siFa7vAGUjdU84AzzBqoyLGKlPEebsuBZuwNWC9i0.";
    packages = with pkgs; [
      firefox
    ];
  };

  ####################
  ## System packages
  ####################
  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    curl
    htop
    google-chrome
    vscode
    lm_sensors  # `sensors` command to read fan/temp data
    pciutils    # `lspci` command to inspect PCI devices (GPU bus IDs, etc.)
    gnomeExtensions.dash-to-dock
    lazygit
    sublime-merge
    dotnet-sdk
    git-credential-manager
    libsecret
  ];
##dotnet
environment.sessionVariables = {
  DOTNET_ROOT = "${pkgs.dotnet-sdk}";
};

  ####################
  ## Programs
  ####################
  programs.firefox.enable = true;

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Allow unfree packages if you need drivers/codecs from non-free sources.
  nixpkgs.config.allowUnfree = true;

#fan
programs.coolercontrol.enable = true;


#git config 
programs.git = {
  enable = true;
  config = {
    user = {
      name = "mitsuha";
      email = "trinhxuanquy2k3@gmail.com";
    };
    credential = {
        helper = "${pkgs.git-credential-manager}/bin/git-credential-manager";
        credentialStore = "secretservice";
      };
  };
};
##VietnamKeybroad
i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      fcitx5-unikey
      fcitx5-gtk
      fcitx5-configtool
    ];
  };
  ####################
  ## Misc
  ####################
  # This value determines the NixOS release from which the default
  # settings for stateful data were taken. It's perfectly fine and
  # recommended to leave this value at the release version of the first
  # install of this system. Before changing this value read the
  # documentation for this option (e.g. man configuration.nix or on
  # https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # CHANGE ME: keep this at your original install version

}

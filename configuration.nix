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

  # Limit how many old generations show up in the boot menu / are kept.
  # Keeps the last 2 generations so you have a fallback if a rebuild breaks something.
  boot.loader.systemd-boot.configurationLimit = 2;

  # Skip the boot menu/countdown entirely, boot straight into the default entry.
  boot.loader.timeout = 0;

  # Automatically garbage-collect, keeping only the 2 most recent generations
  # (matches configurationLimit above, so GC doesn't delete a generation
  # that's still listed in the boot menu).
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-generations +2";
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
  # This Aspire 7 A715-43G unit has an AMD Ryzen 5 5625U (hexa-core,
  # "Barcelo" refresh, Zen 3 cores + Vega 7 iGPU).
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
      amdgpuBusId = "PCI:5:0:0";       # AMD Barcelo iGPU
      nvidiaBusId = "PCI:1:0:0";       # NVIDIA RTX 3050 Mobile
    };
  };

  ####################
  ## Desktop environment
  ####################
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Ensure keyring daemon is enabled (needed even with full GNOME desktop
  # for things like git-credential-manager's secretservice backend below).
  services.gnome.gnome-keyring.enable = true;

  ####################
  ## Keyboard
  ####################
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  ####################
  ## Input method (Vietnamese via fcitx5/Unikey)
  ####################
  # After rebuild, add "Unikey" in Settings > Keyboard > Input Sources
  # (or via the fcitx5 tray icon config UI). Toggle with Super+Space.
  # fcitx5-unikey supports Telex/VNI/VIQR, switchable from its own config panel.
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = [ pkgs.kdePackages.fcitx5-unikey ];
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
  ## Virtualization (KVM/QEMU + libvirt)
  ####################
  # Kernel-level virtualization support (KVM), managed via libvirt.
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true;       # virtual TPM support (needed for some Windows 11 guests)
      # Note: OVMF/UEFI firmware images now ship with QEMU by default —
      # the old `qemu.ovmf` submodule was removed, no config needed here.
    };
  };

  # Polkit + client tooling that talks to libvirtd.
  programs.virt-manager.enable = true;               # full-featured VM manager GUI
  virtualisation.spiceUSBRedirection.enable = true;   # USB passthrough into VMs

  ####################
  ## Cloudflare WARP (1.1.1.1)
  ####################
  # Provides the `warp-cli`/`warp-svc` daemon; connect via `warp-cli register`
  # then `warp-cli connect` after rebuild.
  services.cloudflare-warp = {
    enable = true;
    openFirewall = true; # opens the UDP port WARP needs (2408 by default)
  };

  ####################
  ## Users
  ####################
  users.users.quy = {
    isNormalUser = true;
    description = "quy";
    # "libvirtd" lets this user create/manage VMs without sudo each time.
    extraGroups = [ "networkmanager" "wheel" "libvirtd" ];
    # No password declared for this build.
    # Set one later with: sudo passwd quy
    hashedPassword = "$6$SSyyyAme.ylVhLT3$nU.HCh8B1JNQwXk/1EYbkrjcSUrvOcb7i/jJnhlCyP/2siFa7vAGUjdU84AzzBqoyLGKlPEebsuBZuwNWC9i0.";
  };

  ####################
  ## Services (fingerprint)
  ####################
  services.fprintd.enable = true;

  ####################
  ## System packages
  ####################
  environment.systemPackages = with pkgs; [
    neovim
    kitty
    wget
    git
    curl
    htop
    google-chrome
    vscode
    lm_sensors   # `sensors` command to read fan/temp data
    pciutils     # `lspci` command to inspect PCI devices (GPU bus IDs, etc.)
    gnomeExtensions.dash2dock-lite
    gnomeExtensions.hide-top-bar
    gnomeExtensions.kimpanel
    gnomeExtensions.appindicator
    gnomeExtensions.blur-my-shell
    gnomeExtensions.clipboard-indicator
    lazygit
    dotnet-sdk
    git-credential-manager
    libsecret
    gnome-boxes  # simple libvirt/QEMU VM frontend (uses libvirtd config above)
    cloudflare-warp
    gnomeExtensions.cloudflare-warp-toggle
    gnome-extension-manager
    stremio-linux-shell  # Stremio media center (Tauri-based, avoids broken qtwebengine dep)
    unityhub
  ];

  environment.sessionVariables = {
    DOTNET_ROOT = "${pkgs.dotnet-sdk}";
    GTK_IM_MODULE = "fcitx";
    QT_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
    SDL_IM_MODULE = "fcitx";
    GLFW_IM_MODULE = "ibus"; # some GLFW apps only recognize this value; harmless with fcitx active
  };

  ####################
  ## Programs
  ####################

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Allow unfree packages if you need drivers/codecs from non-free sources.
  nixpkgs.config.allowUnfree = true;

  # Git config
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
  # Remap
  services.keyd = {
  enable = true;
  keyboards.default = {
    ids = [ "*" ];
    settings = {
      main = {
        kp1 = "s";
      };
    };
  };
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
{
  description = "snow";

  nixConfig = {
    abort-on-warn = true;
  };

  inputs = {
    brbd-sync = {
      url = "github:jfly/brbd-sync";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.flake-parts.follows = "flake-parts";
      inputs.uv2nix.follows = "uv2nix";
    };

    clan-core = {
      url = "git+https://git.clan.lol/clan/clan-core";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };

    devshell-init = {
      url = "github:jfly/devshell-init";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-input-patcher = {
      url = "github:jfly/flake-input-patcher";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    google-dav-proxy = {
      url = "github:jfly/google-dav-proxy";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };

    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    jnix = {
      url = "github:jfly/jnix";
      inputs.flake-parts.follows = "flake-parts";
      inputs.git-hooks-nix.follows = "git-hooks-nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };

    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-kodi-piers.url = "github:jfly/nixpkgs/kodi-22.0";

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    on-air = {
      url = "github:jfly/on-air";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    openwrt-imagebuilder = {
      url = "github:astro/nix-openwrt-imagebuilder";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pyproject-build-systems = {
      url = "github:pyproject-nix/build-system-pkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.uv2nix.follows = "uv2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    shtuff = {
      url = "github:jfly/shtuff";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    simple-nixos-mailserver = {
      url = "gitlab:simple-nixos-mailserver/nixos-mailserver";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    systemctl-restore = {
      url = "github:jfly/systemctl-restore";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };

    systems.url = "github:nix-systems/x86_64-linux";

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treeport = {
      url = "github:jfly/treeport";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    vpn-confinement.url = "github:Maroka-chan/VPN-Confinement";

    with-alacritty = {
      url = "github:FatBoyXPC/with-alacritty";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    unpatchedInputs:
    let
      # Unfortunately, this utility requires hardcoding a single system. See
      # <https://github.com/jfly/flake-input-patcher?tab=readme-ov-file#known-issues>.
      patcher = unpatchedInputs.flake-input-patcher.lib.x86_64-linux;
      fetchpatch = patcher.fetchpatch;

      inputs = patcher.patch {
        inherit unpatchedInputs;
        flakePath = ./.;
        patchSpec = {
          nixpkgs.patches = [
            # Fixes CVE-2026-151084 (RCE in immich)
            (fetchpatch {
              name = "exiftool: 13.60 -> 13.68";
              url = "https://github.com/NixOS/nixpkgs/commit/09dc63daaa2c3f5e96acefafb2203d287b7b958b.diff";
              hash = "sha256-TTcjkA8ReXR62/L+APAG0kMv0dmTXgheOqsxIa9GqHc=";
            })
            (fetchpatch {
              name = "immich: 3.4.2 -> 3.4.3";
              url = "https://github.com/NixOS/nixpkgs/commit/c3d234610b4b5505380ea0b3774f5953793c0831.diff";
              hash = "sha256-thqrISLqdblRfvVIiRDZjbbwkrEUd7Q9eScwWcUl1s8=";
            })
            (fetchpatch {
              name = "python3Packages.avahi: fix build";
              url = "https://github.com/NixOS/nixpkgs/pull/596538.diff";
              hash = "sha256-4osIcewpjE2dETxNQHbXtJnkAmcb3w/OrFG/SK5xoTY=";
            })
            (fetchpatch {
              name = "miniflux: add options for all secret files";
              url = "https://github.com/NixOS/nixpkgs/compare/master...jfly:miniflux-add-client-secret-files.diff";
              hash = "sha256-Kee85meB2eys26HYyxot2iSFZL8Xi+ZndH1s/TJIsR0=";
            })

            # `mycli` needs `pymysql` 1.2.4.
            (fetchpatch {
              name = "mycli: 2.20.0 -> 2.32.0";
              url = "https://github.com/NixOS/nixpkgs/commit/6f4edaabebe77509f76aab91916db8f926f537fd.diff";
              hash = "sha256-9Ic7M2xTlmT6FgvSwT4TTG6teS3BrDotacD+CP3Dmfg=";
            })
            (fetchpatch {
              name = "python3Packages.pymysql: 1.2.0 -> 1.2.3";
              url = "https://github.com/NixOS/nixpkgs/commit/16dddec86f69563c856df17c3c58b6ae14d2b619.diff";
              hash = "sha256-cpvyyUCEe4PSWe7OQAu65IkTAv7gpNKcSWko1tQoLxo=";
            })
            (fetchpatch {
              name = "python3Packages.pymysql: 1.2.3 -> 1.2.4";
              url = "https://github.com/NixOS/nixpkgs/pull/596778.diff";
              hash = "sha256-S9e0ExKIemlWJn/ESGqOJ98TqZuQ9OQMnDawJ3SLmcU=";
            })

            (fetchpatch {
              name = "nixos/actkbd: switch to Type=exec rather than forking";
              url = "https://github.com/NixOS/nixpkgs/pull/500207.diff";
              hash = "sha256-3I/VnmMF05KIYMrUBRnqsh+eqCwCKejao6AKy/JEjZo=";
            })
            (fetchpatch {
              name = "mcg: init at 4.0.2";
              url = "https://github.com/NixOS/nixpkgs/pull/509402.diff";
              hash = "sha256-x+/7MqauUdLGQ3FTpcMkwLvltx1Lhrf1iFwB7A66kKY=";
            })
            (fetchpatch {
              name = "scantpaper: 3.0.11 -> 4.0.3";
              url = "https://github.com/NixOS/nixpkgs/pull/588469.diff";
              hash = "sha256-ngrKq3RR7VmykRbWeDBqETSXDT/CxwOYSlim1PpFYmU=";
            })

            # Commits plucked from <https://github.com/NixOS/nixpkgs/pull/578004>,
            # which fixes the build of the sysdig kernel module.
            (fetchpatch {
              name = "linuxPackages.kernelModuleInstallHook: add setup hook";
              url = "https://github.com/B4dM4n/nixpkgs/commit/a537398caef0e5cf99f47a26ef45ef0a97408907.diff";
              hash = "sha256-Lx0lQcMTURVEozXJyx12yQhkoNjY8D4pYFXG5Fb+ac4=";
            })
            (fetchpatch {
              name = "sysdig: install kernel module via kernelModuleInstallHook";
              url = "https://github.com/B4dM4n/nixpkgs/commit/aee1406fb846423c77a0b1b760033ce0fb867113.diff";
              hash = "sha256-DDsDY/yInLy1j35JR8evHHF8DVMUYIrdrHqD6pRCq5Q=";
            })
          ];

          openwrt-imagebuilder.patches = [
            (fetchpatch {
              name = "update hashes";
              url = "https://github.com/astro/nix-openwrt-imagebuilder/compare/main...jfly:nix-openwrt-imagebuilder:update-hashes.diff";
              hash = "sha256-t9EE4k0FjtRijrRPlRCwXjaIY8SaISG3xCW+UUc8Z6U=";
            })
          ];

          clan-core.patches = [
            # We need to allow vars definitions to differ across machines.
            # See the "Ensure the oauth secrets are readable by the Kanidm
            # service" comment in machines/fflewddur/kanidm/default.nix for
            # an explanation why.
            # TODO: rework the kanidm module to be able to use systemd's
            # `LoadCredential` instead (see the `postStartScript`), and get rid of this.
            ./patches/clan-core/allow-differing-shared-generators.patch
            # Clan's intelligent network discovery does not have a mechanism to
            # pick a username:
            # <https://git.clan.lol/clan/clan-core/issues/5812>, and the
            # explicit `targetHost` we specify does not work due to
            # <https://git.clan.lol/clan/clan-core/issues/5813>.
            # As an incredibly quick and dirty hack, we just hardcode clan to
            # use the correct username instead.
            ./patches/clan-core/username-hack.patch
            # Workaround for <https://git.clan.lol/clan/clan-core/issues/4624>.
            ./patches/clan-core/read-build-host-from-env-var.patch
          ];

          flake-parts.patches = [
            # Workaround for <https://github.com/hercules-ci/flake-parts/issues/299>
            ./patches/flake-parts/add-key-to-nixosModules.patch
          ];

          simple-nixos-mailserver.patches = [
            ./patches/simple-nixos-mailserver/fix-mailserverRelease.patch
          ];
        };
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;
      imports = [ ./flake-modules ];
    };
}

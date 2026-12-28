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
            (fetchpatch {
              name = "nixos/nginx: change the priority of services.nginx.checkConfig.skips to be more likely to merge";
              url = "https://github.com/NixOS/nixpkgs/pull/608178.diff";
              hash = "sha256-psKbXNgosICTat57K3DLnUFtHAOEa4TlkAMx3ZERl5Y=";
            })
            (fetchpatch {
              name = "home-assistant-custom-lovelace-modules.restriction-card: 1.2.19 -> 2.1.0";
              url = "https://github.com/NixOS/nixpkgs/pull/608329.diff";
              hash = "sha256-ZABEawFgu/FijtTFzQa0jfp2HiIxxija4HgdhJVgvz4=";
            })
            (fetchpatch {
              name = "nixos/nginx: do not add add proxyWebsockets unless we're actually proxy passing";
              url = "https://github.com/NixOS/nixpkgs/pull/608199.diff";
              hash = "sha256-yEjG7qWE4raCyPEnjwUrkePP/rELWhsLEuNYJnMFg3Y=";
            })

            (fetchpatch {
              name = "vue-language-server: 3.3.14 -> 3.4.3";
              url = "https://github.com/NixOS/nixpkgs/commit/8ff945bad9877925e514ca5475a9866b07f85969.diff";
              hash = "sha256-Vjy4Jlxfb9NsfbCsapW888kzpdBSJGbDr3bTw4vI8aE=";
            })
            (fetchpatch {
              name = "vue-language-server: 3.4.3 -> 3.4.4, remove pnpm_11.27.0 pin, fix build";
              url = "https://github.com/NixOS/nixpkgs/pull/607459.diff";
              hash = "sha256-GmGEUHT5niSnxhGRZhaowOzGEW2HooeAUBhGJd0T8vI=";
            })

            (fetchpatch {
              name = "q-text-as-data: skip python metadata check";
              url = "https://github.com/NixOS/nixpkgs/pull/608149.diff";
              hash = "sha256-U2UEgX1XzeM3xWQi8PjV9bCbZIszyCQ0TeSQbeA2gOo=";
            })
            (fetchpatch {
              name = "python3Packages.discogs-client: fix pname";
              url = "https://github.com/NixOS/nixpkgs/commit/fc0762c1410d0685551726870dd4cd5889f17bd4.diff";
              hash = "sha256-EiTTjLWt8AgDwhyKvC2yYbdl88UioApuhPRUFYZDePs=";
            })
            (fetchpatch {
              name = "python3Packages.pykeepass: fix tests with pyotp 2.12";
              url = "https://github.com/NixOS/nixpkgs/commit/7eb103771ed566f3812a782eeb6de97e84bacb09.diff";
              hash = "sha256-Xrxj1IHUbH5ZHDuPfLCgJXnbjYcXOL9xSQrWj3yzcH8=";
            })

            (fetchpatch {
              name = "inkscape-extensions.silhouette: fix build";
              url = "https://github.com/NixOS/nixpkgs/pull/607960.diff";
              hash = "sha256-8JYplF2YvBAs5jK3xS54Z0uVmxFlUZ+mtK8qaMIHhao=";
            })
            (fetchpatch {
              name = "miniflux: add options for all secret files";
              url = "https://github.com/NixOS/nixpkgs/compare/master...jfly:miniflux-add-client-secret-files.diff";
              hash = "sha256-Kee85meB2eys26HYyxot2iSFZL8Xi+ZndH1s/TJIsR0=";
            })
            (fetchpatch {
              name = "nixos/actkbd: switch to Type=exec rather than forking";
              url = "https://github.com/NixOS/nixpkgs/pull/500207.diff";
              hash = "sha256-3I/VnmMF05KIYMrUBRnqsh+eqCwCKejao6AKy/JEjZo=";
            })
            (fetchpatch {
              name = "mcg: init at 4.0.2";
              url = "https://github.com/NixOS/nixpkgs/pull/509402.diff";
              hash = "sha256-yybBJ6IQvHGi6qiszrt7U+05qKtwlux7adM3VXX9EcI=";
            })
            (fetchpatch {
              name = "scantpaper: 3.0.11 -> 4.0.3";
              url = "https://github.com/NixOS/nixpkgs/pull/588469.diff";
              hash = "sha256-ZdMPLO9UhRdpR/w9sGoNYnR/wXUoctYAGlDYaUUATkg=";
            })
            (fetchpatch {
              name = "kodi: 21.2 -> 22.0";
              url = "https://github.com/NixOS/nixpkgs/pull/592915.diff";
              hash = "sha256-4aLiVwKs9ddLRyP9ItrHy0lB+0Pm31ZKO6R3Fd8/MVQ=";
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
        };
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;
      imports = [ ./flake-modules ];
    };
}

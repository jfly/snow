{
  lib,
  pkgs,
  config,
  ...
}:
{
  options = {
    systemd.services = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { config, ... }:
          {
            options.snow.needsMntMedia = lib.mkOption {
              type = lib.types.bool;
              default = false;
            };

            config = lib.mkIf config.snow.needsMntMedia {
              serviceConfig = {
                # It's tempting to use `unitConfig.RequiresMountsFor = "/mnt/media"` to declare
                # this unit as needing /mnt/media.
                #
                # That works, in that attempting to start this unit will first trigger the
                # `/mnt/media` automount, and we'll wait for the automount to succeed before actually starting.
                #
                # However, if the automount *fails*, then we get marked as "failed with result 'dependency'.",
                # and never get started again (at least, until a human intervenes and runs `systemctl start <unit>`).
                #
                # There's a long thread about this issue upstream titled "restarting systemd service on dependency failure" [0].
                # It was closed once systemd gained the ability to mark a service as `RestartMode=direct` [1].
                # Note that this is something you're expected to use on the dependency (in this case `/mnt/media`),
                # *not* the unit that depends on it. When set, "transitory failures" (such as a service in a restart loop)
                # in dependencies do *not* cause dependent services to get marked as "failed with result 'dependency'.".
                # Instead, they stay pending until their dependency actually starts or finally gives up.
                # This is useful, but unfortunately cannot be used on automount units such as `mnt-media.automount`.
                # (Note, even if we could set `RestartMode` on autmount units, we'd *also* need the ability to set
                # `Restart=` on automount units so they can keep trying to mount, aka "transiently fail").
                #
                # As far as I can tell, the simplest solution is to configure your service to first check (via `ExecStartPre`)
                # if the mount has happened (simply check if the path is a directory will trigger the automount), and
                # make sure your service is configured restart indefinitely on failure.
                #
                # Note: there's some discussion on the mailing list about this which doesn't seem correct/complete to me.
                # As mentioned above, `RequiresMountsFor` isn't enough to avoid getting marked failed due to a dependency: [2].
                #
                # [0]: https://github.com/systemd/systemd/issues/1312
                # [1]: https://github.com/systemd/systemd/pull/27584
                # [2]: https://mid.mail-archive.com/systemd-devel@lists.freedesktop.org/msg50249.html

                # First check if the mount has happened. If it hasn't happened,
                # this will trigger the automount.
                ExecStartPre = lib.getExe (
                  pkgs.writeShellApplication {
                    name = "check-mnt-media-mounted";
                    text = ''
                      echo "Checking if /mnt/media is mounted..."
                      if ls /mnt/media; then
                        echo "/mnt/media looks like it's mounted, proceeding."
                      else
                        echo "Something weird happened while checking if /mnt/media is mounted. Giving up."
                        exit 1
                      fi
                    '';
                  }
                );

                # Try to restart forever, backing off exponentially.
                # From `RestartSteps=` in `man systemd.service`.
                Restart = "on-failure";
                RestartSec = "10s";
                RestartSteps = 4;
                RestartMaxDelaySec = "160s";
              };
            };
          }
        )
      );
    };
  };

  config = {
    # After generating, fetch the value and create a samba user with the credentials:
    # ```console
    # $ clan vars get dallben dallben-samba-credentials/credentials
    # $ ssh fflewddur sudo smbpasswd -a dallben
    # ```
    clan.core.vars.generators.dallben-samba-credentials = {
      files.credentials = { };
      runtimeInputs = with pkgs; [
        xkcdpass
      ];
      script = ''
        # The format of the `credentials` file is specified in `man 8
        # mount.cifs`. Search for "credentials=filename".
        echo "username=dallben" >> $out/credentials
        pass=$(xkcdpass --numwords 4 --delimiter - | tr -d '\n')
        echo "password=$pass" >> $out/credentials
      '';
    };

    fileSystems."/mnt/media" = {
      device = "//fflewddur.ec/media";
      fsType = "cifs";
      options =
        let
          credsPath = config.clan.core.vars.generators.dallben-samba-credentials.files."credentials".path;
        in
        [
          "x-systemd.automount"
          "noauto"
          "credentials=${credsPath}"
          "gid=${toString config.users.groups.media.gid}"
          "forcegid"
          "file_mode=0660" # rw for user and group.
          "dir_mode=0770" # rwx for user and group.
        ];
    };
    # Don't let the mount give up. If it does, then the autofs
    # hook disappears, and the mountpoint ends up looking like
    # a regular empty directory, which makes all the dependent
    # services happy and they start up.
    systemd.units."mnt-media.mount" = {
      overrideStrategy = "asDropin";
      text = ''
        [Unit]
        StartLimitIntervalSec=0
      '';
    };
  };
}

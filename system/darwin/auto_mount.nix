{ lib, pkgs, ... }:
let
  name = "sshfs";
  dir = "/Library/Filesystems/${name}.fs/Contents/Resources/";
  mount_sshfs = pkgs.writeText "mount_sshfs" ''
    #!/bin/sh
    # mount_sshfs [-o opts] //HOSTALIAS/remote/path /mount/point

    LOG=/var/log/mount_sshfs.log
    PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
    SSHFS=${pkgs.sshfs}/bin/sshfs
    log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >> "$LOG"; }

    log "argv: $*"
    # collect every -o passed by autofs / mount(8)
    OPTS=""
    while getopts o:sv f; do
      case $f in o) OPTS="$OPTS,$OPTARG" ;; esac
    done
    shift $((OPTIND - 1))

    # # options passed by autofs are logged but NOT forwarded (libfuse rejects unknown ones)
    # while getopts o:sv f; do :; done
    # shift $((OPTIND - 1))

    SRC=''${1:-}; DIR=''${2:-}
    [ -n "$SRC" ] && [ -n "$DIR" ] || { log "bad args"; exit 64; }

    uid=$(stat -f %u /dev/console)
    sock=$(launchctl asuser  $uid launchctl getenv SSH_AUTH_SOCK)
    [ $uid -ne 0 ] || { log "couldn't retrieve ssh_agent"; exit 2; }

    chown $uid $DIR

    rest=''${SRC#//}
    host=''${rest%%/*}
    rpath=''${rest#"$host"}
    [ -n "$rpath" ] || rpath=/


    detach() {
      if command -v perl >/dev/null 2>&1; then
        perl -MPOSIX -e 'POSIX::setsid(); exec @ARGV or die "exec: $!"' -- "$@"
      else
        "$@"
      fi
    }

    log "mounting $host:$rpath on $DIR using $SSHFS"
    detach launchctl asuser "$uid" sudo -u "#$uid" \
      env HOME="$home" SSH_AUTH_SOCK="$sock" \
      "$SSHFS" "$host:$rpath" "$DIR" -f \
      -o "''${OPTS:+$OPTS,}noappledouble,volname=$host" \
      -o ServerAliveInterval=5,ServerAliveCountMax=2,ConnectTimeout=5 \
      </dev/null >> "$LOG" 2>&1 &
    pid=$!

    is_mounted() { mount | grep -F " on $DIR (" | grep -qv '(autofs'; }
    WAIT_TRIES=30

    i=0
    while [ "$i" -lt "$WAIT_TRIES" ]; do
      if is_mounted; then
        log "mounted after $i polls"
        exit 0
      fi
      if ! kill -0 "$pid" 2>/dev/null; then
        log "sshfs exited before the mount appeared"
        exit 1
      fi
      sleep 0.5
      i=$((i + 1))
    done

    log "timeout waiting for mount; killing pid $pid"
    kill "$pid" 2>/dev/null
    exit 1
  '';
in
{

  system.activationScripts.postActivation.text = lib.mkAfter ''
    install -d -m 755 -o root -g wheel ${dir}
    install -m 755 -o root -g wheel ${mount_sshfs} ${dir}/mount_sshfs
  '';

  # environment.etc."auto_sshfs".text = ''
  #   /Volumes/ftn	-fstype=sshfs,nobrowse	://camille@ftnetwork.duckdns.org/mnt
  # '';
}

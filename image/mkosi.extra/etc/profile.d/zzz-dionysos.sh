# DionysOS defaults come before those of KDE and Debian, and after the user's own settings.
case ":${XDG_CONFIG_DIRS:-}:" in
    *:/usr/share/dionysos/xdg:*) ;;
    *) export XDG_CONFIG_DIRS="/usr/share/dionysos/xdg:${XDG_CONFIG_DIRS:-/etc/xdg:/usr/local/etc/xdg:/usr/etc/xdg}" ;;
esac

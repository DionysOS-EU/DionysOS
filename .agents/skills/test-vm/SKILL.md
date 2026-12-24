---
name: test-vm
description: Build DionysOS images and run them in the test VM. Use it to check any change to image/, or any claim about how the system behaves.
---

# Test VM

`tools/build.py` and `tools/vm.py --help` list the commands. The usual loop:

```bash
tools/build.py 1 --profile test
tools/vm.py load && tools/vm.py start
tools/vm.py act key:meta_l wait:1 type:notes shot:/tmp/menu.png   # mouse and keyboard; look at the image, do not assume
tools/vm.py stop
```

Movements need the graphics card of the host: `tools/vm.py start --gpu`, then `tools/vm.py film /tmp/menu.mp4 key:meta_l wait:1` records them. Look at the frames, for example with `ffmpeg -vf fps=30,tile=6x5`.

`act` takes, in order, `click:X,Y`, `right:`, `double:`, `move:`, `drag:X,Y,X,Y`, `type:TEXT`, `key:ctrl-c`, `wait:SECONDS`, and `shot:FILE`.

A second VM runs beside the first one with its own `DIONYSOS_VM_DIR` and `DIONYSOS_VM_PORT`.

`tools/vm.py try` opens the newest image in a window, in a VM of its own; `try --usb` starts the installer on an empty disk.

Never run the installer window on a real PC: it changes the keyboard of the session.

To test an update, build a higher version, keep `tools/vm.py serve` running in the background, then in the VM:

```bash
sudo systemctl start systemd-sysupdate.service   # takes the newest version in build/updates
sudo systemctl reboot
```

Two profiles break a version on purpose, and the PC must return to the previous one alone: `--profile test,broken-login` (after two waits of 90 seconds) and `--profile test,broken-kernel`.

- Login is `test` / `test`, with password-free `sudo`. SSH listens on the host's loopback only.
- Never publish an image built with a test profile: its password is public and it trusts a throwaway key.
- `/` is read-only. A test that needs to change it proves nothing about the product.
- `tools/vm.py reset` returns to the state just after `load`.
- Report the exact commands and output. Say what was not tested.

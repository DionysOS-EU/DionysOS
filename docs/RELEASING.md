# Releasing

Nothing is public yet: the update server and the release keys do not exist. This page is for maintainers.

## The two keys

Installed PCs accept an update only if its list of files is signed by a key they already know. Two keys are created before the first release:

- the **main key**, on the maintainer's PC, protected by a passphrase, signs every version;
- the **reserve key**, never used, stays offline (two USB sticks in two places). If the main key is lost or stolen, it signs the version that replaces it. Without it, installed PCs could never be updated again.

A maintainer creates them alone. No AI agent, server, or GitHub secret ever receives them.

```bash
gpg --quick-gen-key "DionysOS updates (main)" ed25519 sign never
gpg --quick-gen-key "DionysOS updates (reserve)" ed25519 sign never
gpg --export "DionysOS updates (main)" "DionysOS updates (reserve)" \
    > image/mkosi.extra/usr/lib/systemd/import-pubring.gpg
gpg --armor --export-secret-keys "DionysOS updates (reserve)" > /path/to/usb/dionysos-reserve.asc
```

Copy the reserve key to both USB sticks, check that it can be read back, then remove it from the PC with `gpg --delete-secret-keys "DionysOS updates (reserve)"`. Commit only `import-pubring.gpg`, which is public.

They do not expire: a PC left in a drawer for three years must still be able to update.

## A version

1. `tools/build.py VERSION --profile test`, then the update and repair tests of the `test-vm` skill.
2. `DIONYSOS_SIGNING_KEY=<fingerprint> tools/build.py VERSION`. The build stops if the image does not contain the public keys.
3. Upload `build/release/`, never `build/updates/`, which holds test images with a public password: the two version files first, then `SHA256SUMS.gpg` and `SHA256SUMS`.
4. Update one PC, restart it, then announce the version.

To withdraw a bad version, publish a higher one: an installed PC never goes to a lower number by itself.

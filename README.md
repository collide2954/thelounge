# Patches for The Lounge

This branch holds a series of patches for [The Lounge](https://github.com/thelounge/thelounge), a web client for
Internet Relay Chat (IRC). The branch `master` is a copy of upstream. The file `upstream` names the release that the
series applies to. The directory `patches/irc-framework` holds a second series for the IRC library. No change goes into the source by hand.

## Write the source

```bash
./source.sh
```

The patched source appears in `build/source`, and the patched library in `build/irc-framework`. The script stops at the first patch that does not fit.

## Add a patch

1. Commit the change in `build/source`, with a test of the new behavior and any change to the documentation.
2. Run `git -C build/source format-patch -1 --zero-commit -N -o "$PWD/patches"`.
3. Add the file name to `patches/series`.

For the library, use `build/irc-framework` and `patches/irc-framework` in the same way. Then run
`yarn cache clean irc-framework`, because yarn keeps the old copy while the version is the same.

## Move to a new release

Change the tag and the commit in `upstream`, remove `build`, and run `./source.sh`.

## Run on Fly.io

The first deployment takes these steps. The server needs one machine, because the history and the users are on one volume.

```bash
./source.sh
fly launch --copy-config --no-deploy
fly volumes create thelounge_data --size 1
fly deploy --ha=false
fly ssh console --pty -C "entrypoint add NAME"
```

For later releases, remove `build`, then run `./source.sh` and `fly deploy --ha=false`.

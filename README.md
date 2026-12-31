# dotfiles

Sets up FreeBSD, Fedora and macOS machines.

- `system.sh` sets up the machine: packages and services. Run it once per machine.
- `user.sh` sets up the user: zsh and its config. Run it once per user.

Both accept `--personal`, which adds development tools and databases. Leave it out on servers.

## New machine

Install git if it is missing (`pkg install git` on FreeBSD, `dnf install git` on Fedora), then:

```sh
git clone https://github.com/king-witcher/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

Run `system.sh` as root. On macOS, run it as your own user, without `sudo`:

```sh
./system.sh --personal
```

Then, as your own user:

```sh
./user.sh --personal
```

Log out and back in to start using zsh.

On FreeBSD, `doas` only works for users in the `wheel` group. To add one, as root:

```sh
pw groupmod wheel -m USERNAME
```

On FreeBSD and Fedora, Postgres does not know your user yet. With `--personal`, as root:

```sh
su - postgres -c "createuser --superuser USERNAME"
su - postgres -c "createdb USERNAME"
```

## New user

Log in as the new user, clone the repository and run only `user.sh`.

## Updating

```sh
cd ~/.dotfiles
git pull
```

Changes to the zsh config apply to new terminals. For anything else, run the scripts again with the same options. They skip what is already done, and they never uninstall anything.

## Settings for one machine

Put `.zsh` files in `~/.zshrc.local.d/`. They are not versioned and load last, so they can override anything in `~/.zshrc.d/`.

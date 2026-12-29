# keyring-rs

An SSH agent that loads RSA and Ed25519 keys from Bitwarden.
Supports Linux, macOS, and Windows.

## Install

From the repository:

```sh
cargo install --path crates/keyring-cli --locked
```

## Nix

Run `nix build .` and then `./result/bin/keyring`. The default package installs the
verified GitHub Release archive for Linux or macOS (x86_64 or aarch64), without Cargo.
Use `github:fanxcv/keyring-rs/main` as the `keyring-rs` input and run
`nix flake update keyring-rs` in the consuming flake to upgrade.

To release, update the workspace version and Cargo.lock, then push the matching
`v<version>` tag at the tip of `main`. GitHub Actions builds all four archives,
publishes them with SHA256SUMS and commits `latest.json` back to `main`. Wait for
that commit before updating consumers. No binary or mutable latest URL is committed.

For development, run `nix develop` or use `direnv allow` to load the environment automatically.

## Configure

Create `config.toml` with your Bitwarden personal API key:

```toml
[bitwarden]
api_url = "https://api.bitwarden.com"
identity_url = "https://identity.bitwarden.com"
client_id = "your-client-id"
client_secret = "your-client-secret"
```

Change the URLs for another region or a self-hosted server. Keep this file private.
Your master password is entered interactively when unlocking.

## Use

Start the service in one terminal:

```sh
keyring --config config.toml --path /tmp/keyring.sock
```

In another terminal, connect your SSH client and unlock:

```sh
export SSH_AUTH_SOCK=/tmp/keyring.sock
keyring unlock
ssh-add -L
ssh user@host
```

On Windows, use `\\.\pipe\openssh-ssh-agent` for `--path` and set
`SSH_AUTH_SOCK` to the same value.

The service starts locked and never refreshes automatically.
Use `keyring unlock -t 15m` to lock automatically 15 minutes after a successful unlock.
A bare number is seconds; suffixes `s`, `m`, and `h` are accepted (e.g. `90`, `30s`, `2h`).
Omitting `-t` or using `-t 0` keeps the agent unlocked indefinitely. Manual lock
cancels the timer; refresh starts a new indefinite unlock. Upgrade the running agent
before using timed unlock: an older agent will reject it.

| Command | Description |
| --- | --- |
| `keyring unlock` | Load keys from Bitwarden using your master password. |
| `keyring refresh` | Reload keys, prompting for your master password again. |
| `keyring lock` | Lock the agent and clear loaded keys. |
| `keyring status` | Show the current state and loaded keys. |

Use `keyring status --json` for JSON output.

## License

MIT. See [LICENSE](./LICENSE).

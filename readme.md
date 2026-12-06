# Agentura &mdash; use agents more confidentially

# Installation

Agent installations declared in Nix programming language. First of all you need to install nix
package manager & deployment system.
```sh
curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install | sh -s -- --daemon && \
mkdir -p ~/.config/nix && \
echo 'experimental-features = nix-command flakes' >~/.config/nix/nix.conf && \
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
```

As a next step you need to clone Git repo that contains harness installation definitions:
```sh
git clone git@github.com:stepan-dolgorukov/agentura.git
```

Finally, you need to get access to harness. There're two ways to install harness:

- devShell
```sh
nix develop ./agentura # to create shell with claude, grok, agy harnesses
nix develop ./agentura#$harness # harness ∈ {claude, grok, antigravity}
```
- nix profile
```sh
nix profile add ./agentura#claude
nix profile add ./agentura#grok
nix profile add ./agentura#antigravity
```

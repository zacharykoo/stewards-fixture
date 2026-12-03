# Use Stewards in Ona

1. Create an Ona environment from this fork.
2. In **Ports & Services**, wait for **Stewards** to show **Running**.
3. Open **Browser** and enter `http://localhost:48986` in its address bar.
4. Open **Stewards fixture**. If bb shows its welcome screen, connect Codex. If your GitHub login is missing, run `gh auth login` in this environment's terminal. The project steward starts when both accounts are ready.

Restart the same environment to continue its conversations. Each new environment gets its own bb data.

## Personal install

To make bb available in your other Ona environments, set this repository as your personal dotfiles repo in [Ona preferences](https://app.ona.com/settings/preferences). If you already have dotfiles, copy this repo's `install.sh` under a new name and call it from your existing setup script. The installer puts `bb` and `bb-app` in `~/.local/bin`. The fixture's Ona service installs and starts the Stewards plugin.

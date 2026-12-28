# Contributing

We are building our own Civilization VI overhaul for two rivals: a new map, new rules of war and sharper computer players, on top of the best existing mods. The [README](README.md#what-we-built) shows what is in it.

Two people work on this project, each with their own coding agent. These steps keep that from getting messy.

## First-time setup

1. Accept the GitHub collaborator invitation for this repository. Without it you can read and clone the repository but not push to it.
2. Install Git, or [GitHub Desktop](https://desktop.github.com), which includes it. On a Mac, `xcode-select --install` provides the `git` command.
3. Clone the repository into a folder of its own:

   ```bash
   git clone https://github.com/dringness/CivVI.git
   ```

4. Open that folder in your coding agent and ask it to read `AGENTS.md` first. Some agents load that file on their own.

A useful first prompt:

> Read AGENTS.md, docs/status.md and docs/next-steps.md. Check the open pull requests, then tell me which step we should take next and whether it needs the game.

## Making a change

1. Pull the latest `main`.
2. Check [docs/next-steps.md](docs/next-steps.md) and the open pull requests, so that you don't both build the same thing.
3. Create a branch with a short descriptive name, such as `faster-early-turns`.
4. Make one change per branch.
5. Test it as described in [docs/testing.md](docs/testing.md).
6. Open a pull request that says what changes in the game and what you tested. Say so plainly if it has not been tested online.
7. Wait for the two automatic checks on the pull request, `Installer tests` and `Mod checks`. If one fails, open its details to see why, and fix it before merging.
8. The other person looks it over before it is merged. The installer downloads `main`, so anything merged reaches players the next time they run it.

If a change settles an open question or adds a new one, update `docs/status.md` in the same pull request.

## This repository is public

Anyone can read it, including its history. Never commit passwords, tokens, personal files, save games or game logs. Don't commit Civ VI's own files or DLC content either.

Don't add another author's mod files until their license or written permission allows redistribution, and record that permission in the pull request. Subscribing to a mod on the Steam Workshop does not give us the right to republish it.

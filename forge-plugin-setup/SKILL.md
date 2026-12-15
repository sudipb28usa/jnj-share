---
name: forge-plugin-setup
description: Set up an Atlassian Forge app end to end. Checks and installs prerequisites (Node 22 via NVM, Forge CLI, git), then creates a new app with forge create or clones an existing one, installs dependencies, builds, lints, and deploys to development and installs to a sandbox site after the user approves. Use when the user asks to create, clone, set up, build, deploy or install a Forge or Jira Forge plugin.
---

# Forge plugin setup

This skill sets up a Forge app from zero: prerequisites, project (new or cloned), build, lint, deploy to development, and install to a sandbox Jira site. It asks a few questions first and changes nothing on a machine or in Atlassian until the user approves each step that does.

## How commands run

- Run every command in the terminal and read its output (stdout and stderr) yourself. Do not ask the user to copy output back.
- Run the local setup commands without asking one by one: prerequisite checks, NVM and Node 22 setup, Forge CLI install, `git clone`, `forge create`, `npm install`, the Custom UI build, `forge lint`, and `forge whoami`.
- If a command exits with an error, stop at that step, show the error, and explain the likely cause. Do not try a different fix that changes files or machine state without asking.
- Print a one-line status after each step (for example "Node 22 OK", "lint passed with 0 errors").

## Approval gates (always ask, even in terminal runs)

Ask once, in plain words, before these actions:
- `forge deploy -e development`
- `forge install` or `forge install --upgrade` on the sandbox site
- `forge register` (it creates a new app ID under the user's account)
- Any `sudo` command, or a system package install that needs admin rights
- Installing NVM or the Forge CLI from the internet, unless the user already approved the setup run

The approval for the setup run covers the local steps above. The deploy and install gate is separate and must be answered yes before they run.

Hard rules:
- Deploy and install only to development (`-e development`) and only to the sandbox site the user approved. Never run `forge deploy -e production` or install to any other site.
- Never ask for, print, or store an Atlassian API token, npm token, or other secret. The user runs `forge login` in their own terminal and says "done".
- Do not paste tokens into code, config, or the README.

## Step 1: Detect the operating system

Run `uname -s` (Linux or macOS) or check whether PowerShell is the shell (Windows).

- **Linux or macOS:** continue to Step 2 (Linux branch). macOS users use the same NVM commands; see the README.
- **Windows:** continue to Step 2 (Windows branch).

## Step 2: Check prerequisites

Run `scripts/check-prereqs.sh` (Linux/macOS) or `scripts/check-prereqs.ps1` (Windows). Run the Linux script with `--install` so missing items are installed in the terminal, then read its output. On Windows, run the `.ps1` script and read its output; it reports only, so NVM for Windows still needs the user to install it.

Required:

| Item | Check | Needed for |
|---|---|---|
| Node.js 22 | `node -v` starts with `v22` | Forge CLI and app build |
| npm | `npm -v` | Dependencies |
| git | `git --version` | Cloning existing apps |
| Forge CLI | `forge --version` | Every Forge step |
| NVM | `nvm --version` | Switching to Node 22 |

### Linux or macOS branch

1. If NVM is missing, install it from the official script (`https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh`). Open a new shell or source the NVM profile before continuing.
2. If Node 22 is missing, run `nvm install 22` and `nvm use 22`.
3. If git is missing, ask the user to install it with the system package manager. Do not run `sudo` without a separate approval.
4. If the Forge CLI is missing, run `npm install -g @forge/cli`.

### Windows branch

1. Check whether NVM for Windows is installed (`nvm version`). If it is not, stop and ask the user to install NVM for Windows from https://github.com/coreybutler/nvm-windows/releases, then run this skill again. Do not download the installer for them without approval.
2. Once NVM is present, run `nvm install 22` and `nvm use 22` after the user approves.
3. Check git. If it is missing, ask the user to install Git for Windows.
4. Install the Forge CLI (`npm install -g @forge/cli`) in the terminal.

Stop here until every required item reports OK.

## Step 3: Ask the setup questions

Ask these in one short message. Offer defaults in brackets.

1. **New app or existing app?** (new / clone)
2. If **new**:
   - App name [for example `approval-plugin`]
   - Category: **UI Kit** (no build step) or **Custom UI** (React or HTML in `static/`)
   - Template: list what `forge create` offers, or let the user pick it during `forge create`
3. If **clone**:
   - Repository URL
   - Branch [default branch]
4. Target sandbox site URL [`https://xena-eat-sandbox1-jira.atlassian.net/`]
5. Should the skill deploy to development and install on the sandbox after the build? (yes / no)

## Step 4: Confirm Forge login

Run `forge whoami`.

- If it shows the user's own account, continue.
- If it shows an error or another account, tell the user to run `forge login` in their own terminal with their J&J ID and Atlassian API token, then say "done" so you can check again. Do not handle the token.

## Step 5: Create or clone the app

**New app:**
1. Create a working folder for the app. Ask where the user wants it if that is not clear.
2. Run `forge create` in that folder and let the user answer the interactive prompts, or pass the answers from Step 3 if the installed CLI supports it. Check the CLI help for the exact flags first (`forge create --help`).
3. `forge create` also registers the app under the user's account. Tell the user this before running it.

**Clone:**
1. Run `git clone <repo-url> <folder>` and `git checkout <branch>` inside that folder.
2. Run `forge register` only if `manifest.yml` contains an app ID that belongs to someone else. Ask the user first, because it creates a new app ID under their account.

## Step 6: Install dependencies and build

1. Run `npm install` in the project root.
2. If the category is **Custom UI**, run `cd static`, `npm install`, `npm run build`, `cd ..`.
3. Run `forge lint`. Fix errors only after showing them to the user.

## Step 7: Deploy and install (needs approval)

Show the user the exact actions and ask for approval:

- "Deploy to development with `forge deploy -e development`?"
- "Install on `<sandbox-url>` with `forge install -e development -s <sandbox-url>`?" If the app is already installed on that site, use `forge install --upgrade -e development -s <sandbox-url>` instead, and say so.

Run only the approved commands. Report the deploy output (app version and environment) and the install result.

## Step 8: Finish

Summarize what was done in a few lines. Include:
- the project folder path
- the app version deployed
- the site it was installed on
- next steps: `forge tunnel` for local backend work, `forge logs` while testing

Point the user to the README for the full command list. Do not repeat the steps.

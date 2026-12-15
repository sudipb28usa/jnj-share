# forge-plugin-setup

A GitHub Copilot skill that sets up an Atlassian Forge app: checks and installs prerequisites, creates a new app or clones an existing one, builds it, and deploys and installs it to a sandbox site after you approve each step.

## What it does

1. Detects your OS (Linux, macOS, or Windows).
2. Checks Node.js 22, npm, git, NVM, and the Forge CLI. It installs what is missing only after you approve.
3. Asks a few questions: new or existing app, app name or repository, category (UI Kit or Custom UI), and the sandbox site.
4. Confirms `forge login` with your own account. You enter your token yourself.
5. Runs `forge create` or `git clone`, then `npm install`, the Custom UI build if needed, and `forge lint`.
6. Asks permission, then deploys to `development` and installs on the sandbox site.

It never deploys to production and never handles your API tokens.

## Files

```
forge-plugin-setup/
├── SKILL.md                  # Instructions Claude follows
├── README.md                 # This file
└── scripts/
    ├── check-prereqs.sh      # Linux and macOS prerequisite check (add --install to install after approval)
    └── check-prereqs.ps1     # Windows prerequisite check (reports only)
```

## Install the skill

The folder must be named `forge-plugin-setup` and keep `SKILL.md` at its top level. Copilot reads the skill name from the folder name.

### Option A: GitHub Copilot, personal (all your projects)

Linux or macOS:

```bash
mkdir -p ~/.copilot/skills
cp -r forge-plugin-setup ~/.copilot/skills/
chmod +x ~/.copilot/skills/forge-plugin-setup/scripts/check-prereqs.sh
```

Windows (PowerShell):

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.copilot\skills" | Out-Null
Copy-Item -Recurse forge-plugin-setup "$env:USERPROFILE\.copilot\skills\"
```

### Option B: GitHub Copilot, one repository only

Copy the folder into the repository you want the skill in:

```bash
mkdir -p .github/skills
cp -r forge-plugin-setup .github/skills/
```

Commit `.github/skills/forge-plugin-setup` if the team should share it.

### Option C: GitHub Copilot CLI or VS Code, from a package

If you have the `.skill` file, unzip it and use Option A or B. You can also search for skills with `gh skill` (GitHub CLI 2.90.0 or later).

### Option D: Claude Code

Linux or macOS: `cp -r forge-plugin-setup ~/.claude/skills/`
Windows: copy it to `%USERPROFILE%\.claude\skills\`

### Verify

- In GitHub Copilot Chat or the Copilot CLI, type `/skills` to open the skills list. `forge-plugin-setup` should appear. Or run `/skills info forge-plugin-setup`.
- If it does not appear, reload: start a new chat or session, or run the reload command in the CLI.

## Run the skill

Ask Copilot in plain words, for example:

- "Set up a new Forge plugin called approval-plugin with Custom UI."
- "Clone the Forge plugin from `<repo-url>`, branch `feature/x`, and deploy it to my sandbox."
- "Check my Forge prerequisites."

Copilot will ask the setup questions, then pause before each install, deploy, and install step.

### Windows

Install NVM for Windows first (https://github.com/coreybutler/nvm-windows/releases), open a new PowerShell window, then run:

```powershell
nvm install 22
nvm use 22
```

You can also check the prerequisites yourself:

```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.copilot\skills\forge-plugin-setup\scripts\check-prereqs.ps1"
```

### Linux and macOS

Check prerequisites:

```bash
bash ~/.copilot/skills/forge-plugin-setup/scripts/check-prereqs.sh
```

Install missing items (only run this after you approve):

```bash
bash ~/.copilot/skills/forge-plugin-setup/scripts/check-prereqs.sh --install
```

## Manual commands

Use these if you want to run the steps yourself:

```bash
forge login                      # once, with your J&J ID and Atlassian API token
forge whoami                     # confirm you are signed in as yourself
forge create                     # new app (registers it under your account)
# or: git clone <repo-url> <folder> && cd <folder> && git checkout <branch>
npm install                      # in the project root
cd static && npm install && npm run build && cd ..   # Custom UI only
forge lint
forge deploy -e development
forge install -e development -s https://xena-eat-sandbox1-jira.atlassian.net/
forge install --upgrade -e development -s <site-url>   # if manifest scopes changed
forge logs                       # watch logs while testing
forge tunnel                     # local backend development
```

## Setup questions: decision tree

This is the order Copilot follows when you run the skill. Each question waits for your answer. Defaults are in brackets.

```
START: "set up / clone / deploy a Forge plugin"
│
├─ Detect OS
│   ├─ Linux or macOS ──> check prerequisites (NVM, Node 22, npm, git, Forge CLI)
│   │                     missing item? ──> ask "Install <item>?"  (yes / no)
│   └─ Windows ──> is NVM for Windows installed?
│        ├─ No  ──> STOP. Install NVM for Windows, open a new PowerShell, run again.
│        └─ Yes ──> check Node 22, npm, git, Forge CLI (install after approval)
│
├─ Q1. New app or existing app?
│   ├─ NEW
│   │   ├─ Q2. App name?                [approval-plugin]
│   │   ├─ Q3. Category?                [UI Kit | Custom UI]
│   │   │        Custom UI ──> build step runs in static/ later
│   │   └─ Q4. Template?                pick from the list forge create shows
│   │
│   └─ CLONE
│       ├─ Q2. Repository URL?
│       └─ Q3. Branch?                  [default branch]
│            └─ manifest.yml app ID belongs to someone else?
│                 ──> ask before forge register (yes / no)
│
├─ Q5. Sandbox site URL?                [https://xena-eat-sandbox1-jira.atlassian.net/]
│
├─ Q6. Deploy to development and install on the sandbox now?   (yes / no)
│   ├─ No  ──> stop after npm install, build, and forge lint
│   └─ Yes ──> forge whoami
│        ├─ Your own account ──> continue
│        └─ Another account or error ──> you run forge login, then say "done"
│
├─ Approval 1. Deploy to development?   (yes / no)
│   └─ forge deploy -e development
│
└─ Approval 2. Install on the sandbox?  (yes / no)
    ├─ Not installed yet ──> forge install -e development -s <site-url>
    └─ Already installed ──> forge install --upgrade -e development -s <site-url>
```

Production is never offered. Any `sudo` command, `forge register`, or internet install asks again on its own.

### Branch 1: OS and prerequisites

- **Linux or macOS:** the skill checks the five tools and offers to install what is missing. NVM comes from its official install script, and Node 22 comes from `nvm install 22`.
- **Windows:** the skill stops if NVM for Windows is missing. Install it from https://github.com/coreybutler/nvm-windows/releases, then run the skill again. Once NVM is present, the skill checks Node 22, npm, git, and the Forge CLI.
- **Missing git on either OS:** the skill asks you to install it yourself. It does not install git.

### Branch 2: New app or clone

- **New:** you give an app name, a category (UI Kit or Custom UI), and a template. The skill runs `forge create`, which also registers the app under your account. Tell the skill before it runs.
- **Clone:** you give a repository URL and a branch. The skill runs `git clone` and `git checkout`. It asks before `forge register` if the app ID in `manifest.yml` belongs to someone else.
- **Custom UI** adds a build step in `static/`. UI Kit has no build step.

### Branch 3: Deploy and install approval

- The skill asks two separate yes/no questions, one for deploy and one for install. A "yes" to setup does not cover them.
- The install question changes to `--upgrade` if the app is already on that site.
- Both commands target `development` and the sandbox site you named. The skill never uses production.

## Security notes

- Tokens stay in your password manager or secrets manager. Do not paste them into chat, code, or this README.
- The skill deploys only to `development` and installs only to the site you approve.
- Production deploys are a separate, manual step that needs team approval.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `nvm: command not found` on Windows | Install NVM for Windows, then open a new PowerShell window. |
| `Missing script: build` | Run the build inside `static/`, not the project root. |
| `Can't resolve '@forge/...'` | Run `npm install` in the project root. |
| `forge whoami` shows another account | Run `forge login` again with your own account. |
| Install fails with a permission error | Add the missing scope to `manifest.yml`, deploy, then run `forge install --upgrade`. |

## Status

The `forge tunnel`, `forge whoami`, and `forge uninstall` behavior is not yet verified against the current Forge CLI. Confirm with `forge <command> --help` before relying on it.

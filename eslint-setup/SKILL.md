---
name: eslint-company-setup
description: Install and configure the company ESLint and Prettier standard (@jnj/eslint-config) in a Node.js or React repo. Use when a developer asks to set up, enforce, or adopt the company lint standard or coding style in a project.
---

# Company ESLint and Prettier Setup

Install the shared company lint standard into the project the developer has open, using the steps in this file. Do not copy the rules into the project. The project depends on the shared package, so updates arrive through version changes.

## Settings

Change these values only when the company releases a new standard:

- `CONFIG_PACKAGE`: `@jnj/eslint-config`
- `CONFIG_VERSION`: `v1.0.0`
- `CONFIG_REPO`: `git+https://sourcecode.jnj.com/scm/asx-jlnq/eslint-config.git`

## Before you start

1. Confirm the project root contains `package.json`. If it doesn't, stop and tell the developer to open the project folder.
2. Confirm Node.js 18 or newer is available: `node -v`.
3. Check whether the project has React code: look for `.jsx` or `.tsx` files, or `react` in `package.json`.
4. Check for existing lint or Prettier setup: `.eslintrc*`, `eslint.config.*`, `.prettierrc*`, and `prettier` in `package.json`. Show the developer what exists before changing anything.

## Ask before changing existing files

Ask the developer for approval before you:

- Overwrite or delete any existing `.eslintrc*`, `eslint.config.*`, `.prettierrc*`, or `.vscode/settings.json`.
- Remove any existing lint or Prettier dependency or script.

Do not delete files without approval, even if they conflict with the new setup. Explain the conflict and let the developer decide.

## Steps

1. **Install the shared package and tools.** Use the pinned version from Settings:

   ```bash
   npm install --save-dev "git+https://sourcecode.jnj.com/scm/asx-jlnq/eslint-config.git#v1.0.0" eslint@8 "prettier@^3"
   ```

   If the project has React code, install the runtime packages as dependencies, not dev dependencies:

   ```bash
   npm install react react-dom
   ```

   Install only the packages the project already uses. Do not add React to a backend-only project.

2. **Create `.eslintrc.json`** in the project root:

   ```json
   { "root": true, "extends": ["@jnj"] }
   ```

3. **Update `package.json`.** Add the Prettier config field and the lint scripts. Keep existing scripts, and ask before replacing any script that already has the same name:

   ```json
   "prettier": "@jnj/eslint-config/prettier.config.js",
   "scripts": {
     "lint": "eslint . --ext .js,.jsx --max-warnings 0",
     "lint:fix": "eslint . --ext .js,.jsx --fix",
     "format": "prettier --write .",
     "format:check": "prettier --check ."
   }
   ```

   Add `.ts,.tsx` to the `--ext` lists only if the project has TypeScript files. The shared config covers JavaScript only.

4. **Add `.vscode/settings.json`** if it doesn't exist. Merge with the existing file if it does, after approval:

   ```json
   {
     "editor.defaultFormatter": "esbenp.prettier-vscode",
     "editor.formatOnSave": true,
     "editor.codeActionsOnSave": { "source.fixAll.eslint": "explicit" },
     "eslint.validate": ["javascript", "javascriptreact"]
   }
   ```

5. **Run the check.** Run `npm run lint` and `npm run format:check`. Report the number of errors and warnings, and list the files with the most issues.

6. **Do not auto-fix without asking.** Ask the developer whether to run `npm run lint:fix` and `npm run format`. Explain that these change many files, and that the developer should review the diff afterward.

## Git access

Do not ask for, print, or store a Bitbucket password or token. If `npm install` fails with an authentication error, stop and tell the developer to set up their Bitbucket access, following their team's documentation. Do not try to work around the error.

## Finish

Report in short form:

- The files added or changed.
- The result of `npm run lint` and `npm run format:check`.
- The remaining manual steps, such as fixing violations and installing the ESLint and Prettier VS Code extensions.

Do not commit or push changes unless the developer asks.

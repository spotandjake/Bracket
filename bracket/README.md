# Bracket

This folder contains a work in progress [langium](https://langium.org/) extension for Bracket. Our goal with this isn't to have a fully featured compiler, vscode extension or grammar, but to provide some tooling we can use while developing the spec.

# Workspace overview

- [packages/language](./packages/language/README.md) This contains our language definition, grammar and validators.
- [packages/extension](./packages/extension/langium-quickstart.md) This contains our vscode extension.
- [packages/cli](./packages/cli/README.md) This contains a basic cli that could be turned into a compiler or ast explorer.

## Common workflow

The most common workflow for our needs is,
1) You make a change to the grammar in `./language/src/bracket.langium`
2) Run `npm run langium:generate` & `npm run build`
3) Press f5 (make sure vscode is open to this subfolder), which will launch a vscode instance with the highlighting working.

## What's in the folder?

Some file are contained in the root directory as well.

- [package.json](./package.json) - The manifest file the main workspace package
- [tsconfig.json](./tsconfig.json) - The base TypeScript compiler configuration
- [tsconfig.build.json](./tsconfig.build.json) - Configuration used to build the complete source code.
- [.gitignore](.gitignore) - Files ignored by git

# code-conventions

This repository holds the code conventions that its maintainer uses across projects, so that they are defined once and not again in every project. They are written for people and AI agents alike, and are added little by little.

## How it is organized

The conventions live in [conventions/](conventions/README.md) as plain Markdown files, one topic per file. Those that hold whatever the language, framework or tool are in `conventions/general/`. Every other convention is in a folder named after its subject, such as `conventions/typescript/` for a language or `conventions/github-actions/` for a tool. A folder appears with its first convention.

## Looking up a convention

Start from the [index of topics](conventions/README.md#index). Read the general topics that apply to your work, and then those of the subjects you use. Where a specific rule differs from a general one, the specific rule wins.

## Using the conventions in a project

The conventions are also generated as [Claude Code](https://code.claude.com/docs/en/memory#organize-rules-with-clauderules) rule files in `seed/rules/code-conventions/`, so that agents working in another project follow them. Some of these rules load in every session, and the others only when a matching file is read or edited. An installer that puts them into a project's `.claude/` is still to come. Until then, copy the folder into the project by hand, from the top of this repository. First check that the rule files match the conventions, then copy them:

```sh
scripts/build-seed.sh --check
mkdir -p <project>/.claude/rules
cp -R seed/rules/code-conventions <project>/.claude/rules/
```

To update a project, delete its old `<project>/.claude/rules/code-conventions` folder before copying again, because `cp -R` merges into the old folder and would keep a rule file that was since removed. Save any change made to that folder first.

[Rule files](docs/design/0005-rule-files.md) explains how the files are generated and where each convention loads.

## Finding your way around

- [Conventions](conventions/README.md) lists the conventions and explains how one is written.
- The [documentation index](docs/README.md) lists the project's documentation.
- [Contributing](CONTRIBUTING.md) explains how to open an issue or propose a change.
- The [security policy](SECURITY.md) explains how to report a vulnerability privately.
- The [code of conduct](CODE_OF_CONDUCT.md) applies to everyone who takes part.

## License

This project is available under the [MIT license](LICENSE).

# code-conventions

This repository holds the code conventions that its maintainer uses across projects, so that they are defined once and not again in every project. They are written for people and AI agents alike, and are added little by little.

## How it is organized

The conventions live in [conventions/](conventions/README.md) as plain Markdown files, one topic per file. Those that hold whatever the language, framework or tool are in `conventions/general/`. Every other convention is in a folder named after its subject, such as `conventions/typescript/` for a language or `conventions/github-actions/` for a tool. A folder appears with its first convention.

## Looking up a convention

Start from the [index of topics](conventions/README.md#index). Read the general topics that apply to your work, and then those of the subjects you use. Where a specific rule differs from a general one, the specific rule wins.

## Using the conventions in a project

The conventions are also generated as [Claude Code](https://code.claude.com/docs/en/memory#organize-rules-with-clauderules) rule files in `seed/rules/code-conventions/`, so that agents working in another project follow them. Some of these rules load in every session, and the others only when a matching file is read or edited. The installer, `bin/code-conventions`, puts them into a project's `.claude/` and keeps them up to date there. It needs only Git and a POSIX shell, and it installs nothing outside the project.

Clone this repository once. Then run the installer at the top of the project's Git work tree, or give the project's path:

```sh
git clone https://github.com/stimothy/code-conventions.git
code-conventions/bin/code-conventions --dry-run <project>
code-conventions/bin/code-conventions <project>
```

`--dry-run` prints what the installer would do and writes nothing. A run writes the rule files into `.claude/rules/code-conventions/`, and a guide for the project and an install record into `.claude/code-conventions/`. Commit them in the project. The guide explains what was installed, how a project leaves a subject out, how it departs from a convention in a rule file of its own, and how to remove the conventions by hand.

A project leaves out a subject it has no use for with `--without <subject>`, such as `--without databases` in a project with no database, and brings it back with `--with <subject>`. The install record keeps the choice, so later runs leave the subject out too. `general` cannot be left out. A subject that a newer version adds is installed by default, and the run that brings it announces it with the `--without` option that leaves it out. A first install announces every subject that can be left out, so run it with `--dry-run` first to choose, and give `--without` on that first install. A subject left out on a later run has its files deleted only if Git tracks them. When the install is not committed yet, the installer keeps the files and reports them as untracked. Commit the install and run the installer again to delete them.

To update a project, run `git pull` in the clone and run the installer again. It updates each file that is unchanged since it was installed, deletes a file that the new version no longer ships when it is unchanged and Git tracks it, and keeps and reports a file that was edited. A clone checked out at a release tag installs that release. If the conventions were copied into the project by hand before, the first run adopts the files that are identical and keeps and reports the others, so the simplest start is to save any change made to the copied folder outside it, delete the folder, and then run the installer.

[Rule files](docs/design/0005-rule-files.md) explains how the files are generated and where each convention loads, and [Installer](docs/design/0006-installer.md) explains how the installer decides each file and what it refuses.

## Finding your way around

- [Conventions](conventions/README.md) lists the conventions and explains how one is written.
- The [documentation index](docs/README.md) lists the project's documentation.
- [Contributing](CONTRIBUTING.md) explains how to open an issue or propose a change.
- The [security policy](SECURITY.md) explains how to report a vulnerability privately.
- The [code of conduct](CODE_OF_CONDUCT.md) applies to everyone who takes part.

## License

This project is available under the [MIT license](LICENSE).

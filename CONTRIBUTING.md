# Contributing

Thank you for your interest in this project. Everyone who takes part is expected to follow the [code of conduct](CODE_OF_CONDUCT.md).

## Opening an issue

Search the [existing issues](https://github.com/stimothy/code-conventions/issues) first. If yours is not there, [open a new one](https://github.com/stimothy/code-conventions/issues/new/choose) with the bug report or feature request form, or a blank issue if neither fits.

Never report a security vulnerability in an issue. Follow the [security policy](SECURITY.md) instead.

## Proposing a change

For anything larger than a small fix, open an issue first, so that the idea can be discussed before you spend time on it.

1. Fork the repository and create a branch in your fork.
2. Make your change, and keep it to one topic. Update any documentation the change affects. If you add or change a convention, follow [the guide to the conventions](conventions/README.md).
3. If you added, changed or removed a convention, regenerate the rule files in `seed/rules/`, which are built from the conventions and never edited by hand. A new convention first needs its line in `seed-sources/scopes.txt`, which [Rule files](docs/design/0005-rule-files.md) explains. Then run the generator, and commit `seed/` together with your change:

   ```sh
   scripts/build-seed.sh
   ```

   `scripts/build-seed.sh --check` tells you whether the seed is current, and writes nothing. It also runs on every pull request, and a pull request whose seed is not current cannot merge. If you changed the generator itself, also run its test with `sh scripts/test-build-seed.sh`. The generator needs only a POSIX shell, and its test also needs Git.

   If you changed the installer `bin/code-conventions`, the guide `seed/code-conventions/README.md` or the generator, or renamed or removed a convention, run the installer's test with `sh scripts/test-installer.sh`. It needs Git, and it installs only into throwaway repositories of its own. Both tests and [ShellCheck](https://www.shellcheck.net) also run on every pull request on Linux, where a failure is reported without blocking the merge.
4. If you changed a Markdown file, lint it. This needs [Node.js](https://nodejs.org/) 22 or later. Install the linter once, then run it:

   ```sh
   npm ci --ignore-scripts
   npm run lint:md
   ```

   `npm run lint:md:fix` fixes what can be fixed automatically. The same check runs on every pull request, and it must pass on a branch that contains the latest `master` before the pull request can merge.
5. Open a pull request against `master` and fill in the template. Write its title in the [Conventional Commits](https://www.conventionalcommits.org/) form, such as `docs: explain the setup`. Pull requests are squash merged, so the title becomes the commit message.
6. Leave the `release-label` check to the maintainer. It fails until the maintainer gives the pull request a label that says what kind of release it becomes, so you need not worry when it fails at first.
7. Answer the review comments. CodeRabbit, an automated reviewer, may also comment, and its comments are answered like any other. Every review conversation must be resolved before the pull request can be merged.

The `master` branch changes only by pull request. The maintainer reviews and merges them, and [each merge is released automatically](docs/design/0004-releases.md).

## Finding your way around

The [documentation index](docs/README.md) lists the project's documentation.

The maintainer develops this project with the [Claude War Table](.claude/war-table/README.md), a team of AI agents. You do not need to use it to contribute.

## License

By contributing, you agree that your contributions are licensed under the project's [MIT license](LICENSE).

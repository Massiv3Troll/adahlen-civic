# Contributing to Civic

Thank you for helping improve Civic. By participating, you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Before you start

- Search the [issues](https://github.com/Massiv3Troll/adahlen-civic/issues) and pull requests for related work.
- For a substantial change, open an issue first to discuss the problem and approach.
- Report suspected vulnerabilities privately as described in the [Security Policy](SECURITY.md), not in a public issue.
- Do not include private information, credentials, or material you do not have permission to share.

## Development

Install Git and Hugo 0.170.1 or later. Fork and clone the repository, replacing `YOUR-USERNAME` below with your GitHub username, then create a branch for your change:

```sh
git clone https://github.com/YOUR-USERNAME/adahlen-civic.git
cd adahlen-civic
git switch -c my-change
sh tests/smoke.sh
```

The smoke test creates a temporary site and checks draft creation, bundled attachments, pagination, subdirectory URLs, and warning-free builds. Set `HUGO_BIN` to a Hugo executable to test a specific version. To try the theme with your own Hugo site, follow the [installation and configuration guide](README.md#installation) and preview with `hugo server --buildDrafts`.

## Submit a pull request

1. Make a focused change and update documentation or tests where appropriate.
2. Run `sh tests/smoke.sh` and describe any checks you could not run.
3. For visual or interactive changes, check mobile and desktop layouts, light and dark modes, keyboard navigation, and screen-reader behavior as applicable. Include screenshots when useful.
4. Commit your changes, push your branch to your fork, and open a pull request against `main`.
5. Describe the problem, your changes, and any related issue. Be prepared to respond to review feedback.

Automated checks do not replace manual accessibility testing. See the [Accessibility statement](ACCESSIBILITY.md) for reporting and testing guidance.
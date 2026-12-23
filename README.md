# gh-lockdown

Make a public GitHub repository look-but-don't-touch: the code stays public, every inbound channel is closed.

One bash script, packaged as a [`gh`](https://cli.github.com) extension. It audits by default and changes nothing until you pass `--apply`.

## Why

GitHub can now switch pull requests off, but a real "no contributions" posture is spread over four settings pages and five API endpoints, and one of those settings silently expires. This checks all of them in one command and exits non-zero when something has drifted.

## Install

```sh
gh extension install sbabicz/gh-lockdown
```

Needs `gh`, logged in as an admin of the repositories you point it at. Works with the bash 3.2 that macOS ships.

## Use

```sh
gh lockdown OWNER/REPO                           # audit: exit 1 on drift
gh lockdown --apply OWNER/REPO                   # enforce, then audit
gh lockdown --apply --actions=local OWNER/REPO   # keep CI, but only actions from your own repos

# every public repo of an org
gh repo list ORG --visibility public --json nameWithOwner --jq '.[].nameWithOwner' | xargs gh lockdown --apply
```

```
$ gh lockdown octo/demo
octo/demo
  DRIFT pull_requests          true (want false)
  ok    issues                 false
  DRIFT actions                all (want off)
  DRIFT workflow_token         write (want read)
  ...
```

## What it sets

| Setting | Value |
| --- | --- |
| Pull requests, issues, wiki, projects, discussions | off |
| GitHub Actions | off, or with `--actions=local` on with `local_only` (no third-party actions or reusable workflows) |
| Default workflow token | read-only, cannot approve pull requests |
| Fork pull request workflows | approval required for all external contributors |
| Interaction limit | collaborators only, which also blocks commit comments |

## What it cannot do

- **Stop forks.** GitHub does not let you disable forking of a public repository. Your license decides what a fork may do.
- **Make the interaction limit permanent.** GitHub caps it at six months. Run `--apply` twice a year; the audit reports it as drift once it lapses.
- **Set organization policy.** It works repository by repository. Set the organization-wide Actions policy once in the organization settings.

## Check

```sh
./test.sh   # no network needed
```

## Contributing

Not accepted. This repository is locked down with itself.

## License

MIT

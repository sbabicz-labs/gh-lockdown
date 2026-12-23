# gh-lockdown

Make a public GitHub repository look-but-don't-touch: the code stays public, every inbound channel is closed, and every released version is frozen to its commit hash.

One bash script, packaged as a [`gh`](https://cli.github.com) extension. It audits by default and changes nothing until you pass `--apply`.

## Why

GitHub can now switch pull requests off, but a real "no contributions" posture is spread over several settings pages and seven API endpoints, and one of those settings silently expires. This checks all of them in one command and exits non-zero when something has drifted.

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
  DRIFT immutable_releases     false (want true)
  DRIFT tags_locked            false (want true)
```

The audit only reads. `--apply` writes the settings below and then audits again, so the last thing you see is the real state. Running it twice changes nothing the second time.

## What it sets

| Setting | Value |
| --- | --- |
| Pull requests, issues, wiki, projects, discussions | off |
| GitHub Actions | off, or with `--actions=local` on with `local_only` (no third-party actions or reusable workflows) |
| Default workflow token | read-only, cannot approve pull requests |
| Fork pull request workflows | approval required for all external contributors |
| Interaction limit | collaborators only, which also blocks commit comments |
| Releases | immutable: once published, a release cannot be changed and its tag cannot be reused |
| Tags | a ruleset named `gh-lockdown tags` covers every tag: it cannot be moved or deleted, and nobody is on the bypass list, admins included. New tags can still be created |
| Actions in workflows (`--actions=local` only) | must be pinned to a full commit hash, never to a tag or branch |

## Releasing from a locked repository

Releases and tags are permanent after `--apply`, so check before you publish: a version name can be used once.

```sh
git tag v1.2.0                      # on the commit you want to release
git push origin v1.2.0              # from here on the tag names this commit for good
gh release create v1.2.0 --verify-tag --title v1.2.0 --notes "What changed"
git rev-parse v1.2.0                # the hash your users pin to
```

Publish the hash next to the version, and tell users to pin to the hash.

## What it cannot do

- **Stop forks.** GitHub does not let you disable forking of a public repository. Your license decides what a fork may do.
- **Make the interaction limit permanent.** GitHub caps it at six months. Run `--apply` twice a year; the audit reports it as drift once it lapses.
- **Undo a release.** That is the point. To withdraw a version, publish a newer one and say so.
- **Protect commits that no tag points to.** Tags are frozen, branches are not: an admin can still rewrite a branch. Pin to the hash of a released version.
- **Store the hash-pinning rule while Actions is off.** GitHub drops it, so it is set and audited only with `--actions=local`.
- **Set organization policy.** It works repository by repository. Set the organization-wide Actions policy once in the organization settings.

## Check

```sh
./test.sh   # no network needed; uses jq for one check if it is installed
```

## Contributing

Not accepted. This repository is locked down with itself.

## License

MIT

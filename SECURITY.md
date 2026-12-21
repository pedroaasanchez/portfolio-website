# Security

## Reporting a vulnerability

Please report security issues privately through GitHub's
[private vulnerability reporting](../../security/advisories/new) for this
repository rather than opening a public issue.

## Secret handling

Nothing secret belongs in this repository. Where each kind of value lives:

| Value | Where it lives |
|---|---|
| Personal / Impressum data, bio, timeline, projects, portrait | A separate private content repository, checked out into the gitignored `content/` at build time |
| Content repository read token | GitHub Actions secret `CONTENT_REPO_TOKEN` (read-only Contents on that one repository) |
| Cloudflare deploy credentials | GitHub Actions secrets `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID` |

Older commits contain public Firebase client config from when the site used
Firestore. Those keys only identify a project and are not secret; see
`.gitleaks.toml`.

### Recommended deploy token scope

`CLOUDFLARE_API_TOKEN` only needs **Account → Cloudflare Pages → Edit** on the
one account. Don't use a global API key.

### Automated checks

`.github/workflows/secret-scan.yml` runs [gitleaks](https://github.com/gitleaks/gitleaks)
over the full history on every push and pull request. `.gitleaks.toml`
allowlists only those old public Firebase keys. To scan locally before
pushing:

```
gitleaks git .
```

If a real secret is ever committed: revoke/rotate it first, then remove it.
Deleting the file in a new commit does not remove it from history.

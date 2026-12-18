# Security

## Reporting a vulnerability

Please report security issues privately through GitHub's
[private vulnerability reporting](../../security/advisories/new) for this
repository rather than opening a public issue.

## Secret handling

Nothing secret belongs in this repository. Where each kind of value lives:

| Value | Where it lives |
|---|---|
| Personal / Impressum data (name, address, phone, email, bio) | GitHub Actions secrets (`LEGAL_*`), written to the gitignored `lib/personal_info.dart` at build time |
| Cloudflare deploy credentials | GitHub Actions secrets `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID` |
| Firebase service-account / admin keys | Never in this repo. Keep them local (gitignored) or in a secret store |
| Firebase client config (`lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`) | Committed on purpose, see below |

### Why the Firebase API keys are committed

Firebase client API keys only identify the project; they ship inside every
web build anyway and are
[not secret](https://firebase.google.com/docs/projects/api-keys). Data access
is controlled by **Firestore security rules**, which are not in this repo. The
site only reads `timelineEvents` and `portFolioItems`, so the rules should allow
public `read` on those two collections and deny every `write` and every other
collection. If you fork this, also restrict your web API key to your domains
(HTTP referrers) in Google Cloud Console.

### Recommended deploy token scope

`CLOUDFLARE_API_TOKEN` only needs **Account → Cloudflare Pages → Edit** on the
one account. Don't use a global API key.

### Automated checks

`.github/workflows/secret-scan.yml` runs [gitleaks](https://github.com/gitleaks/gitleaks)
over the full history on every push and pull request. `.gitleaks.toml`
allowlists only the public Firebase keys above. To scan locally before
pushing:

```
gitleaks git .
```

If a real secret is ever committed: revoke/rotate it first, then remove it.
Deleting the file in a new commit does not remove it from history.

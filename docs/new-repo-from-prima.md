# Making a new repo from prima

Prima is already a GitHub template, so a new repo is one button away.
These steps get it from that button to a clean first PR.

## 1. Create the repo (on GitHub)

1. Open `github.com/Eaprime1/prima` and press **Use this template** → **Create a new repository**.
2. Owner: `Eaprime1`. Name: the new repo's name.
3. Choose **Private** to start if the repo will hold anything not yet checked for personal or location data. It can go public later.
4. Leave **Include all branches** off, so only `main` comes across.
5. Press **Create repository**.

GitHub copies the files, not prima's history, branches, secrets or settings.

## 2. Run the first-run tool (in a terminal)

```bash
git clone https://github.com/Eaprime1/NEW-REPO-NAME
cd NEW-REPO-NAME
bash tools/new_from_prima.sh --name "Display Name" --slug new-repo-name
```

That is a dry run: it lists what it would do and changes nothing. When the
list looks right, run it again with `--apply`, then commit on a branch:

```bash
bash tools/new_from_prima.sh --name "Display Name" --slug new-repo-name --apply
git checkout -b first-setup
git add -A && git commit -m "Set up from the prima template"
git push -u origin first-setup
```

What `--apply` does, without deleting anything:

- moves prima's PR journeys, and copies its turn log, changelog and identity, into `.prima-origin/` as carbonites;
- resets `turns/log.md` to its header and starts a fresh `CHANGELOG.md`;
- writes a starter `.sovran/identity.md` for the new repo;
- sets `name` and `slug` in `prima.yaml`;
- writes `.prima-origin/ORIGIN.md` saying where the repo came from and when.

## 3. Settings to check (on GitHub)

| Setting | Why | Where |
|---|---|---|
| Secret `CLAUDE_OAUTH_KEY_PRIMA` | Turns on the Claude review on PRs. Without it the review step says so and passes. | Settings → Secrets and variables → Actions → Secrets |
| Variable `PAGES_ENABLED` = `true` | Only if you turn GitHub Pages on. Without it the Pages workflow skips instead of failing. | Settings → Secrets and variables → Actions → Variables |
| `.github/CODEOWNERS` | Defaults to `@eaprime1`; change it if someone else owns this repo. | the file itself |

## 4. Fill it in

1. `bash tools/scan_lexeme.sh` lists the unfinished markers left from the template.
2. Write `world/`, `quests/`, `seeds/` and `guides/` as the README describes, or remove the folders the new repo doesn't need in its first PR.
3. Open the first PR with the template in `.github/PULL_REQUEST_TEMPLATE.md`.

## Worth knowing

- **The First Sparklization Journey files are not in the template.** The docx (about 3 MB) and the jpg (about 1 MB) moved out of `main` so they don't copy into every new repo. They are kept whole on prima's branch `keep/first-sparklization-journey-files` and in `main`'s history before this change. "Use this template" leaves that branch behind unless "Include all branches" is ticked.
- **Open PRs on prima don't travel.** Merge a prima PR first if the new repo should have its change.

# Git Quick Reference

**Authored by:** Kevin Pledger

**Verified (and occasionally updated) by:** Claude and ChatGPT/Codex

**Last updated:** December 23, 2026

Git, GitHub, and GitLab — ordered by how often it actually gets used: daily workflow first, emergencies last.

---

## 1. Workflow for Committing, Pushing, and Pulling (Not Just Daily -- Every Time)

### 1a. Start of Session (Using GitHub, Sitting Down at Either PC)

| \# | Command | Does |
| --- | --- | --- |
| 1 | `git status --show-stash` | Read the branch name first. Is it the one you meant to work on? Check for changed files and local stashes. |
| 2 | `git pull --rebase` | Get whatever the OTHER machine pushed since your last push here (Do this BEFORE you push.) |
| 3 | `git status` | Confirm everything is up to date |

**Wrong branch or unexpected changes? STOP before pulling.** The right branch might be a feature branch. A stash count is a reminder to run `git stash list` on this PC. Figure out what they are before pulling. Commit them or stash them if you need to keep them. (See §7 for more on `git stash`.)

> 1. `git pull --rebase` fetches upstream changes and replays your local, unpublished commits on top of them. Avoid rebasing commits other people have already based their work on.
> 2. Remember the Mnemonic: "Pull when you sit down, push when you get up." The committing-point ritual below covers the "get up" half.

### 1b. When Committing (and Pushing)

**Notes:**
1. **Remember the Mnemonic:** "Pull when you sit down, push when you get up." The committing-point rituals below cover the "get up" half.
2. `git pull --rebase` fetches upstream changes and replays your local, unpublished commits on top of them. Avoid rebasing commits other people have already based their work on.

**Choose 2a OR 2b** in either table. Run `git diff --staged --stat` before committing to check what you picked up.

#### 1b.1. At Home (Using GitHub)

| \# | Command | Does |
| --- | --- | --- |
| 1 | `git status` | See what's changed since last commit |
| 2a | `git add .` | Stage all changes (new, modified and deleted files) from the current directory down |
| 2b | `git add -A` or `git add --all` | Stage all changes (new, modified and deleted files) in the whole working tree |
| 3 | `git commit -m "Message in past tense"` | Save changes to history |
| 4 | `git pull --rebase` | Get whatever the OTHER machine pushed since your last push here (Do this BEFORE you push.) |
| 5 | `git push` | Send commits to GitHub |
| 6 | `git log --oneline [-#]` | Show commit history, one line each [optional: the last # of commits] |

#### 1b.2. At Work (Using LLNL GitLab)

**Important:** If you are not on site *and* connected to the wired network, make sure you are on the VPN first!

| \# | Command | Does |
| --- | --- | --- |
| 1 | `git status` | See what's changed since last commit |
| 2a | `git add .` | Stage all changes (new, modified and deleted files) from the current directory down |
| 2b | `git add -A` or `git add --all` | Stage all changes (new, modified and deleted files) in the whole working tree |
| 3 | `git commit -m "Message in past tense"` | Save changes to history |
| 4 | `git push` | Send commits to GitLab |
| 5 | `git log --oneline [-#]` | Show commit history, one line each [optional: the last # of commits] |

#### 1c. How to Push to `kwpledger-site`: Avoiding "GH013: Repository rule violations found for refs/heads/main"

- **Symptom to Avoid:** `git push` is rejected with `! [remote rejected] main -> main (push declined due to repository rule violations)`.
- **Cause:** The repo has a ruleset requiring a status check — e.g. `Required status check "Workers Builds: kwpledger-site" is expected` — before anything lands on `main`. A direct push can *never* satisfy it: the check runs against a commit on the remote, and the rule won't let the commit reach the remote. Chicken and egg.
- **How to Avoid It/Fix It:** Direct pushes to `main` are impossible in this repo. Always route through a temporary branch. Your commit is already safe locally — only the push failed, nothing needs redoing.

Give the branch a **disposable, descriptive name** (e.g., `updating-runbox-mcp-tag-to-1.1`), never a reusable one like `updates`. It's `<name>` below.

| \# | Command | Does |
| --- | --- | --- |
| 1 | `git switch -c <name>` | Creates a <name> branch off main and switches to it |
| 2 | `git push -u origin <name>` | Publishes the branch and sets it to track `origin` |
        
At this point, Git will give you a link to follow:

```powershell
remote: Create a pull request for '<name>' on GitHub by visiting:
remote:      https://github.com/kwpledger/kwpledger-site/pull/new/<name>
```

Create the PR as directed and wait for Workers Builds to go green. Then merge the PR. Go back to PowerShell.

| \# | Command | Does |
| --- | --- | --- |
| 3 | `git switch main` | Get off the merged branch |
| 4 | `git pull --ff-only` | Fast-forward if possible. If it fails after a squash or rebase merge, keep both branches and inspect the history before cleanup |
| 5 | `git branch -d <name>` | Delete local branch (refuses if unmerged) |

If **Automatically delete head branches** is ticked in the repo's Settings → General, you're done — it removed the GitHub copy at merge time. If not, one more:

| \# | Command | Does |
| --- | --- | --- |
| 6 | `git push origin --delete <name>` | Delete it on GitHub |

Also worth setting once: `git config --global fetch.prune true`. A deleted remote branch then shows as `[origin/<name>: gone]` in `git branch -vv` instead of quietly pulling nothing.

---

## 2. More on Committing

### 2a. Pre-Commit Checklist

- [ ] Saved all scenes in Unity (`Ctrl` + `S`) — and the project itself
- [ ] Ran `git status` to see what's actually changing
- [ ] Commit message describes what was done, in **past tense**. Additional details go in the message body if needed (see §2c).
- [ ] Not committing `Library/`, `Temp/`, or other generated cruft

Unity-specific pre-commit settings live in `Unity Quick Reference.md` §8.

### 2b. More Commands

| Command | Why it's useful to know |
| --- | --- |
| `git commit -am "msg"` | Stage and commit modified **tracked** files in one step. It does not include new untracked files |
| `git commit --amend --no-edit` | Stage the forgotten scene first. Fold all staged changes into the last unpublished commit and keep its message |
| `git commit --amend` | Edit the last unpublished message. Any staged changes go into the commit too |

### 2c. Multi-line Commit Messages

You do **not** have to cram everything into one line.

| Command | Does |
| --- | --- |
| `git commit -m "Summary" -m "Details"` | Creates a commit with a summary, a blank line, and a detailed description |
| `git commit` | Opens your configured text editor so you can write as much as you need |

**Example:**

```bash
git commit -m "Fixed player movement" -m "Corrected diagonal movement speed and prevented the player from moving while the pause menu is open."
```

**Resulting commit message:**

```text
Fixed player movement

Corrected diagonal movement speed and prevented the player from moving while the pause menu is open.
```

> 1. Each additional `-m` creates a new paragraph, automatically separated by a blank line.
> 2. Keep the first line short and descriptive. Put the details in the body.
> 3. `git log --oneline` shows only the summary. `git log` shows the full message.

---

## 3. Pinning a Version (Tags)

A tag is a permanent label on one commit — "this is v0.1.1." Annotated tags (`-a`) carry a date, author, and message, so use them for versions.

⚠️ `git push` does **not** send tags. Pushing the tag is its own step (#6).
⚠️ Once a tag is pushed, treat it as permanent. Get the commit right *before* tagging.

### 3a. Pinning the Version to the Next Commit

| \# | Command | Does |
| --- | --- | --- |
| 1 | `git pull` | Make sure you're tagging the latest |
| 2 | `git status` | Check nothing that belongs in this version is uncommitted |
| 3 | `git add .` → `git commit -m "..."` → `git push` | Commit and push pending changes for this version, if any |
| 4 | `git log --oneline -5` | Confirm the top commit is the one to tag |
| 5\* | `git tag -a vX.Y.Z -m "vX.Y.Z: what's in it"` | Create the tag on the current commit |
| 6 | `git push origin vX.Y.Z` | Send the tag to GitLab/GitHub |
| 7a | **GitHub:** Releases → Tags | Verify it's there |
| 7b | **GitLab:** Code → Tags | Verify it's there (optional: "Create release") |

> To tag an older commit, substitute §3b Step 3 for Step 5, then push the tag in Step 6.

### 3b. Related

| \# | Command | Does |
| --- | --- | --- |
| 1 | `git tag` | List all tags |
| 2 | `git show vX.Y.Z` | Show the tag's message and the commit it points to |
| 3\* | `git tag -a vX.Y.Z <hash> -m "..."` | Tag an older commit instead of the current one |
| 4 | `git tag -d vX.Y.Z` | Delete a tag locally (only safe if it was never pushed) |
| 5 | `git push origin --delete vX.Y.Z` | ⚠️ Delete a pushed tag — only if nobody has pulled it yet |

*First done 10/21/2026 — conduct-of-operations-fluid-simulation, v0.1.1.*

---

## 4. Investigating

### 4a. Checking for Changes

| Command | Shows |
| --- | --- |
| `git diff` | Unstaged changes |
| `git diff --staged` | Staged-but-not-committed changes |
| `git diff --stat` | See the scope of changes without reading the entire diff |
| `git diff --staged --stat` | Check what you're actually about to commit |

### 4b. Checking the Repository and Branch

| Command | Shows |
| --- | --- |
| `git rev-parse --show-toplevel` | Show the repository root |
| `git branch -vv` | Show the current branch and its upstream |

### 4c. History and Merges

| Command | Shows |
| --- | --- |
| `git log` | Full commit history with details |
| `git log --oneline -20` | Last 20 commits only — far more readable |
| `git show <hash>` | What changed in one specific commit |
| `git log --oneline --graph --all` | Branches and merges visualized in the terminal |

**Only while the operation is in progress**

| Command | Does |
| --- | --- |
| `git rebase --abort` | Back out of a troublesome rebase |
| `git merge --abort` | Attempt to return to the pre-merge state |

### 4d. LFS Issues

| Command | Shows |
| --- | --- |
| `git lfs ls-files` | Files tracked by Git LFS |
| `git lfs pull` | Retrieve missing LFS file contents |
| `git lfs status` | Inspect pending LFS changes |

---

## 5. Branching & Switching

| Command | Does |
| --- | --- |
| `git branch` | List branches |
| `git branch <name>` | Create a new branch |
| `git switch <name>` | Switch to an existing branch — safer than `checkout` |
| `git switch -c <name>` | Create a new branch and switch to it immediately |
| `git merge <name>` | Merge a branch into the current branch |
| `git branch -vv` | List branches **with** tracking info and how far behind each is |
| `git branch -d <name>` | Delete a merged branch (refuses if it has unmerged work) |
| `git push origin --delete <name>` | Delete the branch on GitHub/GitLab too |

---

## 6. Reverting & Restoring

### 6a. `git restore`

| Command | Does |
| --- | --- |
| `git restore <file>` | Discard unstaged changes in one file |
| `git restore --staged <file>` | 	Unstage a file without losing your edits |
| `git restore .` | Discard all unstaged changes in the current directory |
| `git restore --source=<hash> <file>` | Restore one file from a past commit without moving HEAD |

### 6b. `git reset`

| Command | Does |
| --- | --- |
| `git reset HEAD~1` | Undo the last commit and unstage changes, keeping working files |
| `git reset --soft HEAD~1` | Undo the last commit, preserving the index and working files |
| `git reset --hard <hash>` | ⚠️ Move the current branch back to that commit and reset tracked files |
| `git reset --hard HEAD` | ⚠️ Discard staged and unstaged changes to tracked files |

> **Before a hard reset on either PC** — `git reset --hard` discards staged and unstaged edits to tracked files. Unrelated untracked files usually survive, but Git can remove files or folders that block a tracked path. Save anything you need first.
>
> **Already pushed?** A reset affects this PC. If you reset behind the remote, a normal push will usually be rejected. **Stop there.** A force-push can remove commits from the remote branch, including work from the other PC. Check both PCs for unpushed work and compare their branches with the remote. To undo a published change without rewriting history, use `git revert <hash>`.

### 6c. Others

| Command | Does |
| --- | --- |
| `git revert <hash>` | Create a new commit that reverses an earlier commit |
| `git clean -nd` | Preview untracked files and directories that would be removed |

---

## 7. Temporarily Putting Work Aside (Stashing)

**Kevin Note 2026-12-23:** I have always found `git stash` to be confusing. I think I have it figured out now though. From Google AI:

> **What `git stash` is actually for**
> 
> `git stash` sets unfinished work aside and resets your working tree back to the last commit — usually so you can switch branches or pull updates without committing half-done code.
> 
> If you stash just those two files (`git stash push -u -- path/to/file1 path/to/file2`), Git removes their changes from your working folder completely until you run `git stash pop`. That works, but it adds an extra step where you can forget to pop them back later (or hit merge conflicts when you do).

| Command | Does |
| --- | --- |
| `git stash push -u -m "Description"` | Put aside tracked changes and untracked files |
| `git stash list` | Show saved stashes |
| `git stash show -p -u` | Inspect the latest stash |
| `git stash apply` | Restore the latest stash and keep the stash |
| `git stash pop` | Restore the latest stash and remove it if successful |
| `git stash drop` | Delete the latest stash |

> **IMPORTANT:** Stashes are LOCAL. They do not travel to the other computer when you push. Commit and push anything you need there.

---

## 8. LLNL GitLab Access

**Remote:** `sd-git.llnl.gov` — **internal only.**

### 8a. Creating a New GitLab Repo from Local

1. Create the blank project in the GitLab UI (do NOT add a README).
2. Run these commands in your local project folder:
    ```powershell
    git remote add origin git@sd-git.llnl.gov:pledger2/YOUR-REPO-NAME.git
    git push -u origin main
    ```

### 8b. Verify Your VPN Status First

Must be on the lab network (on-site) or connected to VPN (working from home) before:

- `git push`
- `git pull`
- `git fetch`
- `git clone`

Local commits work fine without VPN. Verify the remote with `git remote -v`.

---

## 9. Home Projects Using Two Computers for One Project

To start a new project (local on Machine 1) and continue it as local on the Machine 2:

1. Per project (one time on Machine 1, in `.\claude-code-projects\[name-of-project]\`):

    | \# | Command |
    | --- | --- | 
    | 1 | `git init` |
    | 2 | `git add .` |
    | 3 | `git commit -m "Initial commit"` |
    | 4 | `gh repo create [name-of-project] --private --source=. --push` |

2. On Machine 2, pick any folder and go to it. It does not need to have the same drive letter or match the path:

    | \# | Command |
    | --- | --- | 
    | 1 | `git clone https://github.com/kwpledger/[name-of-project].git` |
    | 2 | (Only if the repo has a package.json in its root)<br>`npm install` |

> `node_modules/` is gitignored on purpose. it's large, machine-specific, and fully derivable. `npm install` reads `package.json` and re-downloads everything locally.

---

## 10. Troubleshooting

### 10a. "fatal: not a git repository"

1. Look at the PowerShell prompt.
2. If it isn't `PS D:\[program]-projects\[name-of-project]>`, you're in the wrong folder.
3. Fix: `cd "D:\[program]-projects\[name-of-project]"`
4. Better: open PowerShell from inside the project folder --> right-click --> **Open in Terminal**.

> **The silent version of this bug:** a folder that isn't a repo at all throws the fatal error. Being in the *wrong repo* throws nothing. Run `git remote -v` or `git status` to confirm which project you're looking at.

### 10b. Things I Learned the Hard Way

- `.gitignore` and `.gitattributes` must start with a dot, no prefix.
- Adding a file to `.gitignore` does nothing once Git already tracks it. Use `git rm --cached <file>`.
- `git add <deleted-file>` works **only if Git already tracks that file** (it matches the index entry and stages the deletion). `fatal: pathspec '...' did not match any files` means the path isn't on disk *or* in the index—usually an untracked file, an already-committed deletion, or a typo.

- `Library/` should **never** be tracked. Unity regenerates it.
- If `Temp/` gets tracked, untrack it with `git rm -r --cached Temp/`.
- Commit often, small and focused.
- `warning: LF will be replaced by CRLF` is fine. Ignore it.
- Rebase replays commits on a new base. Check which commits are unpublished before rebasing. If you hit a conflict and need to back out, use `git rebase --abort`.
- `git checkout <hash>` with **no filename** detaches HEAD — the whole project jumps to that commit.
    - To revert one file instead: `git restore --source=<hash> <file>`
    - To escape detached HEAD: `git switch main`, then `git restore .`
- `remote ref does not exist` on a branch delete means the host already removed it at merge.

### 10c. Things I Learned from Someone Else **BEFORE** I Learned Them the Hard Way

- LFS is per-machine, not per-repo. Run `git lfs install` once on the second machine *before* you clone any projects. If you skip it, your FBX/textures/video come down as tiny text "pointer" files instead of the real assets, and Unity opens to a pile of broken pink/missing references. Your `.gitattributes` travels with the repo, but the LFS *program* has to be present locally on each PC.
- Watch GitHub's LFS quota. This is the one that might actually bite you. GitHub's free tier is 10 GiB of LFS storage and 10 GiB/month bandwidth. A Unity project with baked lighting, video files, and high-res textures blows past that fast, and every git clone/big pull on the laptop spends bandwidth. If a project is asset-heavy, either add metered billing (not cheap; as of 7/30/26, additional storage is $0.07 per GiB and additional data transfer out is $0.0875 per GiB) or see about keeping that particular project on your LLNL GitLab instead, which has its own limits.
- **Push rejected?** Read the reason first. For a non-fast-forward rejection, check the branch and working tree, then run `git fetch` and `git status`. Rebase unpublished work only after confirming the upstream. Resolve conflicts or abort before retrying. For GH013 on kwpledger-site, see §1c.

### 10d. `git pull` Says "Already up to date", but Files Are Missing

- **Symptom:** GitHub shows files that aren't in your local folder. `git pull` reports `Already up to date.` and changes nothing.
- **Likely cause** — You pulled on a different branch. Git can fetch several branches, but a plain pull normally integrates the current branch's upstream. Check `git branch -vv`. The example below assumes you intended to work on `main`.
- **Fix:**

    | \# | Command | Does |
    | --- | --- | --- |
    | 1 | `git status` | Read **On branch** and check for unsaved work before switching |
    | 2 | `git switch main` | Switch only if main is the intended branch |
    | 3 | `git pull --ff-only` | Stop if the branches have diverged |
    | 4 | `git branch -d <stale>` | Optional. Check the branch against main below **before** deleting it |

- `Your branch is behind 'origin/main' by N commits, and can be fast-forwarded` is the **safe** message. No merge, no conflict — the pointer just slides forward.

> **Before deleting, prove nothing is stranded on it:**
> - `git merge-base --is-ancestor <branch> origin/main && echo "fully merged"`
> - Prints the message = every commit on that branch is already in `main`, safe to delete.
> - No confirmation? Stop and inspect. A squash merge can preserve the changes under a different commit ID.

**The trap:** `git status` has said `On branch <wrong-thing>` the entire time. It doesn't read as a warning, so you skim past it. When a pull comes back empty and you expected files, check the branch before you check the network.

*Seen 9/6/2026 — kwpledger-site, branch `updates`, stranded a month, 44 commits behind, two docs apparently "missing."*

### 10e. Escaping the `(END)` Prompt

- **Symptom:** A long `git log` / `git diff` / `git branch` fills the screen and stops at a line reading `(END)` or `:`. Typing does nothing useful.
- **Cause:** Git pipes long output through a *pager* (`less`), a separate program from the 1980s. You're not stuck in Git — you're inside `less`.
- **Fix:** Press `q`.
- **Other keys inside the pager:**

    | Key | Action |
    | --- | --- |
    | `q` | Quit back to the prompt |
    | `Space` / `b` | Page down / page up |
    | `j` / `k` or arrows | Scroll one line |
    | `/text` + Enter | Search forward (`n` = next match) |
    | `g` / `G` | Jump to top / bottom |

- **Avoiding it:**
    - One-off: `git --no-pager log --oneline`
    - Never page again: `git config --global core.pager cat`
    - Page only when output exceeds one screen: `git config --global core.pager "less -FRX"`
- **Also applies to:** `man` pages, `top`, `htop`, and anything else that hands output to `less`. `q` works in all of them.

---

## 11. In Case of Dire Emergency

> **Before a hard reset on either PC** — `git reset --hard` discards staged and unstaged edits to tracked files. Unrelated untracked files usually survive, but Git can remove files or folders that block a tracked path. Save anything you need first.
>
> **Already pushed?** A reset affects this PC. If you reset behind the remote, a normal push will usually be rejected. **Stop there.** A force-push can remove commits from the remote branch, including work from the other PC. Check both PCs for unpushed work and compare their branches with the remote. To undo a published change without rewriting history, use `git revert <hash>`.

### 11a. "Oh crap. Where did my commit go?"

| Command | Does |
| --- | --- |
| `git reflog` | Show recent local movements of HEAD |
| `git show <hash>` | Inspect a potentially lost commit |
| `git branch rescue <hash>` | Give that commit a branch so you can recover it |

Reflog is local and entries expire. It can help recover commits
after a reset, rebase, or branch deletion. It cannot reliably
recover changes you never committed or stashed.

### 11b. When All Else Has Failed

[dangitgit.com](https://dangitgit.com) — or the saltier [ohshitgit.com](https://ohshitgit.com).

Both cover:
- Committed to the wrong branch
- Need to undo a commit that was already pushed
- Accidentally committed sensitive files
- Lost work in a detached HEAD state
- Made a mess and want to nuke everything and start over


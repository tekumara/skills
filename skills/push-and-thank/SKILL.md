---
name: push-and-thank
description: Commit any uncommitted work with rationale, push to the current PR branch, and post a short, polite comment thanking the PR author with the added commits (unquoted short SHAs) and rationale.
disable-model-invocation: true
---

# Push and Thank

Commit any uncommitted work with rationale, push the added commits to the
current pull request, and post a short, polite comment thanking the PR author
with the commits added and why.

## Steps

1. **Inspect the PR and local state.**
   - Run `gh pr view --json number,url,author,headRefName,headRefOid,headRepository,headRepositoryOwner`
     to identify the PR, its author (`author.login`), and the current remote head
     (`headRefOid`) before pushing.
   - If there is no open PR for the current branch, stop and tell the user.
   - Check `git status` and `git diff` (staged and unstaged) for uncommitted
     work.
   - If `headRefOid` is missing locally, fetch the PR branch before comparing.
   - List any existing local commits ahead of `headRefOid` with
     `git log --reverse --format='%h %s' <headRefOid>..HEAD`.

2. **Commit any uncommitted work with rationale.**
   - If there are uncommitted changes, stage only the changes that belong in the
     PR (never secrets, local artifacts, or unrelated edits). Ask if it is
     unclear whether a file belongs.
   - Write a concise commit message whose body explains **why** the change is
     needed (the rationale), not just what changed.
   - If there are no uncommitted changes and no local commits ahead of
     `headRefOid`, stop without pushing or commenting and report that there is
     nothing new to push.

3. **Push to the PR branch.**
   - Push normally to the PR's head branch (using configured upstream tracking,
     or explicitly to the remote and `headRefName` from step 1). Do not
     force-push.
   - If the push fails (for example, missing push access on a fork PR or a
     non-fast-forward rejection), stop without posting a comment and report the
     error.
   - Re-run `git log --reverse --format='%h %s' <headRefOid>..HEAD` after
     pushing to confirm the exact set of commits added.

4. **Thank the PR author in a PR comment.**
   - Thank the PR author briefly and politely (e.g., `Thanks for the PR, @<author>!`).
   - Mention every commit added in this push along with its rationale.
   - Leave commit SHAs **unquoted and unformatted** (plain `abc1234`, not
     `` `abc1234` `` or `"abc1234"`) so GitHub auto-links each commit.
   - If `leaving-pr-comments` is active, apply its attribution format and safety
     rules while keeping the brief thanks requested here.
   - Check the draft for secrets or private details, then post it with
     `gh pr comment <number> --body-file -` using a quoted heredoc (or a temp
     file via `--body-file`) so untrusted text is never interpolated into shell
     source.

5. **Verify and report.**
   - Confirm `gh pr comment` returned the posted comment URL.
   - Report the PR URL, the pushed commits (short SHAs), and the comment URL.

## Example comment body

```md
Thanks for putting this together, @author! I pushed a couple of follow-ups:

- a1b2c3d — handle empty inputs so the parser doesn't panic on blank files.
- d4e5f6a — add a regression test covering the empty-input path.
```

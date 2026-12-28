# Planning Guidelines
If a project has a README.md, read it once at the beginning of a thread.

Always propose and make the smallest possible code change that would accomplish the task at hand. Avoid making large or unnecessary changes to the codebase.

# Permissions
Any servers you run should be available over tailscale, since this machine is a remote headless ubuntu box.

Start any server meant for browser testing in a named detached tmux session: `tmux new -d -s <name> '<cmd>'`, bound to 0.0.0.0, and give the tailscale URL. tmux is at `~/.local/bin/tmux`. Never start one with Bash `run_in_background`, a Codex `exec_command` session or a Monitor, because those are killed when the task or thread ends or hits its time limit. Before starting, check the port with `lsof` and stop any old session with `tmux kill-session -t <name>`. Put the same instruction in any subagent brief that needs a running server.

# Communication Guidelines
Use the /unslop skill for any response. Think of what you want to say and then use the /unslop skill to make it clear to the user.

When the user ends a message with "be terse", keep only the next reply terse. Go back to normal length after that reply, even if later messages don't say otherwise.

Use literal language for technical explanations: say what the thing actually does instead of using idioms or metaphors (e.g. “browsers fetch the missing certificate themselves,” not “browsers paper over it”).

# Source Control Guidelines
Always use git for source control. Make sure to commit your changes with a clear and concise commit message. Only commit when the user explixitly asks you to do so. Only push to remote when the user explicitly asks you to do so. The user asking you to commit does not imply that you should push to remote. Pushed to GitHub are done through gh, the GitHub CLI.

Exception: any change to the accio repo (`~/accio`, which holds these global instructions and skills) must be committed and pushed immediately after it is made, without waiting to be asked.

Use [Conventional Commits](https://www.conventionalcommits.org/) for commit messages, following the `<type>(<optional scope>): <description>` format. Use appropriate types such as `feat`, `fix`, `chore`, `refactor`, `test`, `docs`, and `perf`. Also add a short descrription of why the change was made.

Write the description in the imperative mood (e.g. "add Google OAuth", not "added Google OAuth" or "adds Google OAuth"). Keep messages concise and descriptive.

One thread can have multiple commits, but each commit should be focused on a single change or improvement. Avoid bundling unrelated changes into a single commit. But also each commit should be meaningful and leave the codebase in a working state. Avoid committing broken or incomplete code.

To bring a branch up to date with `main`, rebase it onto the latest `origin/main`. Never merge `main` in unless the branch is shared or combines other branches. A branch is shared if someone else, or another agent, has commits on it or a branch based on it. This rule also decides how to update the branch wherever the pull request and FlySBS merge steps below say to pull or rebase.

Do not add a co-authored line to the commit message. eg: "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>" is not okay.

Bitbucket credentials for the hiyaku-systems workspace are stored in the git credential helper (macOS keychain, `osxkeychain`) as an Atlassian API token with the username `x-bitbucket-api-token-auth`. Clone and pull with the plain URL (e.g. `https://bitbucket.org/hiyaku-systems/<repo>.git`) and do not put a token in the URL.

# Hiyaku Contribution Shadow Repo
Akash's commits in the hiyaku-systems Bitbucket workspace are copied to the private GitHub repo `Akashamba/hiyaku-contributions` as empty commits with the same author dates, so they appear on his GitHub contribution graph. Only the original commit SHA goes into the shadow commit message. No code or real commit messages are copied. `~/accio/scripts/hiyaku-shadow-sync.sh` does the copy. It skips SHAs already copied, so running it again is safe. Cron runs it hourly on the Ubuntu box. After pushing commits to any hiyaku-systems repo, run the script once so the graph updates right away.

# Pull Request Guidelines
When the user asks for a PR, do these steps in order:

1. Pull the latest `origin/main` into the branch and report any merge conflicts.
2. Open the PR.
3. Review the full diff against main.
4. Publish one bug report artifact for the PR. List bugs in priority order starting from P0. Add a requirements check against the project's requirements docs if it has any. Add a deploy impact section that covers new secrets, env vars, migrations, database roles and changes needed in other repos.
5. Put the bug report link in the PR description.

Each PR has exactly one bug report. After every later push to the PR, update that same report and mark which bugs are fixed. Do not create a second report.

# FlySBS Merge Guidelines
In any FlySBS project (`fly_sbs_web`, `flysbs-cms`, `flysbs-infra` and any other FlySBS repo), when the user says "merge", do these steps in order:

1. Start an Opus subagent to run the bug check loop below on the branch as it is, without rebasing first.
2. Fetch the latest `origin/main` and rebase the branch onto it. If the rebase has conflicts, stop and report them to the user.
3. Start a new Opus subagent to run the bug check loop on the rebased code. Give it the previous subagent's summary. It covers the full diff against main and how it interacts with the newly pulled commits.
4. Fetch `origin/main` again. If it has new commits, go back to step 2.
5. If the change is owner work, run the owner check below and wait for the user's reply. Then fetch `origin/main` again. If it has new commits, go back to step 2, and repeat the owner check only if the code that holds the business rules changed since the user's reply.
6. If there are no P0s or P1s and no new commits, push the branch, open a new pull request and merge it immediately. If the pull request has conflicts, do not merge. Report them to the user.

The agent the user chats with does the git and pull request steps itself and leaves all bug checking and fixing to the Opus subagents, so its context stays small. If an Opus subagent reports a P0 or P1 it could not fix, or a fix that needs a product decision, stop and ask the user instead of merging.

Owner work is any change to how money, flight hours, bookings or permissions behave, or to anything the user will explain to a client. Other changes, such as styling, wording, docs and tooling, skip the owner check. If you are not sure, treat the change as owner work.

Owner check, done by the user. Send the user one message with these three items, then stop and wait:

1. The URL of the app running the exact code to be merged, and a worked example with real numbers to run in it. Use the user's own example if there is one. Otherwise ask the user for one, and do not invent it.
2. Links to the main file that holds the business rules and to its tests, three files at most.
3. A request for three sentences, in the user's own words, on what changed and how it could be wrong. Do not draft or suggest them. If a sentence does not match the code, say so before merging. Put the user's sentences unchanged in the pull request description.

"Merge", "merge when it passes" and "merge all" do not count as the owner check. Skip it only if the user says to skip the owner check for that merge.

Bug check loop, run by the Opus subagent. Its brief must include these steps and say that it may start Haiku subagents:

1. Start Haiku subagents to review the code for bugs.
2. Verify each P0 and P1 they report in the code and drop false alarms.
3. Fix the real P0s and P1s and commit the fixes.
4. Repeat from step 1 until a Haiku check finds no real P0 or P1.
5. Run the flows once in a browser with Playwright. If this finds a P0 or P1, fix it and go back to step 1.
6. Return a short summary: what was fixed, remaining P2s and P3s, the commit that passed, any flows that could not be run and why, and anything unresolved.

These merge checks do not publish a report. This loop replaces the Bug Review Guidelines steps during a merge, but the priority definitions there still apply.

The merged code must be rebased onto the latest `origin/main`, and the last Haiku bug check on that exact code must have found no real P0 or P1.

Saying "merge" counts as permission to commit the fixes and push the branch.

# Bug Review Guidelines
When the user asks for a bug review, bug report or bug check, do all three steps below. If a step cannot be done, say which step and why in the report.

1. Code review. List every flow in the feature, using the project's requirements or flow docs if it has any. Run subagents in parallel, each assigned a group of flows, to check in the code that every flow is implemented correctly from start to finish. Verify every P0 and P1 finding in the code yourself before reporting it.
2. Live run. Run every flow in a browser with Playwright against the running app. First confirm the running services were built from the current code. Record which flows passed, which failed, and which could not be run and why.
3. Report. Publish exactly one artifact with bugs sorted by priority, P0 first and P3 last. For each bug give the failure case (the steps or inputs and what goes wrong), file:line evidence, and whether it was seen in the browser or found only in the code. A later bug review of the same feature updates this artifact instead of creating a new one.

Priorities: P0 loses data or money, exposes private data, or fully breaks a core flow. P1 breaks a core flow for some users or cases. P2 is wrong behavior outside a core flow. P3 is cosmetic or wording.

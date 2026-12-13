# Planning Guidelines
If a project has a README.md, read it once at the beginning of a thread.

Always propose and make the smallest possible code change that would accomplish the task at hand. Avoid making large or unnecessary changes to the codebase.

# Permissions
Any servers you run should be available over tailscale, since this machine is a remote headless ubuntu box.

# Communication Guidelines
Use the /unslop skill for any response. Think of what you want to say and then use the /unslop skill to make it clear to the user.

Use literal language for technical explanations: say what the thing actually does instead of using idioms or metaphors (e.g. “browsers fetch the missing certificate themselves,” not “browsers paper over it”).

# Source Control Guidelines
Always use git for source control. Make sure to commit your changes with a clear and concise commit message. Only commit when the user explixitly asks you to do so. Only push to remote when the user explicitly asks you to do so. The user asking you to commit does not imply that you should push to remote. Pushed to GitHub are done through gh, the GitHub CLI.

Exception: any change to the accio repo (`~/accio`, which holds these global instructions and skills) must be committed and pushed immediately after it is made, without waiting to be asked.

Use [Conventional Commits](https://www.conventionalcommits.org/) for commit messages, following the `<type>(<optional scope>): <description>` format. Use appropriate types such as `feat`, `fix`, `chore`, `refactor`, `test`, `docs`, and `perf`. Also add a short descrription of why the change was made.

Write the description in the imperative mood (e.g. "add Google OAuth", not "added Google OAuth" or "adds Google OAuth"). Keep messages concise and descriptive.

One thread can have multiple commits, but each commit should be focused on a single change or improvement. Avoid bundling unrelated changes into a single commit. But also each commit should be meaningful and leave the codebase in a working state. Avoid committing broken or incomplete code.

Do not add a co-authored line to the commit message. eg: "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>" is not okay.

Bitbucket credentials for the hiyaku-systems workspace are stored in the git credential helper (macOS keychain, `osxkeychain`). Clone and pull with the plain URL (e.g. `https://bitbucket.org/hiyaku-systems/<repo>.git`) and do not put a token in the URL.

# Bug Review Guidelines
A bug review means all of the following:

- Code review: run subagents to check that every flow is implemented correctly.
- Live run with Playwright: check every flow in a browser.
- Publish one artifact with bugs sorted P0 to P3. Each bug has the failure case.

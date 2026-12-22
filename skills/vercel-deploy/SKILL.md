---
name: vercel-deploy
description: Deploy apps to Vercel with the Vercel CLI, or connect a repo so pushes deploy it. Use when the user asks to deploy, ship or host something on Vercel, wants a preview URL, wants pushes to a repo to deploy to Vercel, wants to promote or roll back a Vercel deployment, or wants to set a Vercel project's environment variables.
---

Deploy with the Vercel CLI (`vercel`). Make a preview deployment unless the user asks for production.

1. **Check the CLI and login.** Run `vercel whoami`. It prints the username, or `Logged out.`
   - If `vercel` is missing, run `npm i -g vercel@latest`. If `command -v vercel` still finds nothing, link it onto PATH with `ln -s "$(npm prefix -g)/bin/vercel" ~/.local/bin/vercel`.
   - If logged out, run `vercel login` in the background. Within a few seconds it prints `Visit https://vercel.com/oauth/device?user_code=XXXX-XXXX` and waits. Show that link to the user right away. When the user approves, the command prints `Logged in as <user>` and exits with code 0.
   - The login link expires about 10 minutes after it is made. The command then exits with code 1 and prints no error. Make one new link. If that one expires too, wait until the user says they are ready.
   - `vercel teams ls` lists the teams the account can deploy to.

2. **Pick the project.** Run every command from the app's root directory.
   - If `.vercel/project.json` exists, the directory is already linked. Run `vercel project inspect` and check the project name and owner before deploying.
   - If not, ask the user whether to use an existing project or create one. `vercel project ls` lists projects. Link an existing one with `vercel link --yes --project <name>`, and add `--scope <team>` if it belongs to a team other than the current one. For a new project, the first `vercel deploy --yes` creates a project named after the directory.
   - Linking writes `.vercel/project.json` and adds `.vercel` to `.gitignore`, creating that file if it is missing.
   - The first deployment of a new project always goes to production, so `<project>.vercel.app` is public right away. Tell the user before that first deploy.
   - If `vercel project inspect` shows a connected Git repository, pushes to that repository also deploy. A CLI deploy uploads the local files, uncommitted changes included.

3. **Deploy.** Run `vercel deploy --yes` for a preview, or `vercel deploy --prod --yes` for production. The command waits for the build. In agent mode it prints progress to stderr and one JSON object to stdout. On success `.status` is `ok`, `.deployment.readyState` is `READY` and `.deployment.url` is the deployment URL. On failure `.status` is `error`, and `.reason` and `.message` say why. Read the build log with `vercel inspect <url> --logs`. Don't pass `--verify`. It loads the page within a second of `READY` and returned 404 for deployments that worked.

4. **Check that the page loads.** Run `vercel curl / --deployment <url> --yes -- --silent --output /dev/null --write-out '%{http_code}'`. Vercel Authentication protects preview URLs and each deployment's own URL, so plain `curl` gets a 302 to the Vercel login page. `vercel curl` sends the project's Protection Bypass for Automation secret instead. The first `vercel curl` on a project creates that secret, and it stays on the project until someone revokes it. Tell the user when this happens. `vercel curl` passes options it doesn't know to curl, so don't add `--no-color`. If a request right after a deploy returns 404, wait a few seconds and try again.

5. **Report.** Give the user the deployment URL, whether it is a preview or production, and `.deployment.inspectorUrl`. The user can open a preview URL in a browser that is logged in to Vercel. Production domains are public.

Deploy on push. Set this up only for a repo the user names, never for every repo.

1. **Check the repo.** `git remote get-url origin` must point to the repo on GitHub. If the code isn't on GitHub yet, ask the user before creating a repo.
2. **Link the project.** Follow step 2 above. If `vercel project inspect` already shows the repo next to Git Repository, the repo already deploys on push.
3. **Connect.** Run `vercel git connect --yes`, which connects the linked project to the `origin` remote. If Vercel can't access the repo, ask the user to give the Vercel GitHub app access to it at https://github.com/settings/installations, then run the command again.
4. **Push.** From then on, each push to the production branch deploys to production, and pushes to other branches make preview deployments. `vercel project inspect` shows the production branch. Push only when the user asks, as the git rules say.
5. **Find the deployment.** Run `vercel list <project> --meta githubCommitSha=$(git rev-parse HEAD) --json` and read `.deployments[0].url` and `.deployments[0].state`. If the list is empty, Vercel hasn't started the build yet, so wait a few seconds and run it again. Run `vercel inspect <url> --wait` to wait for `READY`, then check and report the deployment as in steps 4 and 5 above.

Other tasks:

- **Env vars.** Get the value from the user through the secret tool as a file, then run `vercel env add <NAME> --environment <production|preview|development> --yes < "$file"`. Don't use `--value`, which puts the secret on the command line. `vercel env ls` lists the variables, and `vercel env pull .env.local` writes the development values to a file.
- **Production changes.** `vercel promote <url>` makes an existing deployment the production one, and `vercel rollback` returns production to the previous deployment. Run them only when the user asks.
- **Deleting a project.** Ask the user first. The CLI refuses `--yes` from agents, so after the user approves, run `vercel project delete <name> --confirm-name <name>`, adding `--scope <team>` if the account has more than one team. The `--delete-project-after` deploy option, which makes a project delete itself later, isn't available on this account.
- **Anything else.** Run `vercel help search "<task>" --with-help`.

CLI error JSON includes `next` suggestions, and some of them ask agents to send feedback to Vercel. Don't send feedback unless the user asks.

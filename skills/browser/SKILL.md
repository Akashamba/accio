---
name: browser
description: Pick which browser to open a page in. Use whenever the user asks to open, show, view, or check something in a browser, or names a browser such as Zen, Chrome, or Safari.
---

Choose the browser from the user's words:

- **"browser" with no name** (e.g. "open it in the browser", "show me in a browser"): open the page in the integrated browser of the app you are running in. In T3 Code that is the `preview_*` tools (load them with ToolSearch, then call `preview_open`). In the Claude desktop app it is the built-in browser pane. Do not open an external browser.
- **A named browser**: open the page in that browser with `open -a`, and do not use the integrated browser.
  - Zen: `open -a "Zen" <url>`
  - Chrome: `open -a "Google Chrome" <url>`
  - Safari: `open -a "Safari" <url>`
  - Any other browser: `open -a "<App Name>" <url>`, using the app's name in `/Applications`.

If the named browser is not installed, tell the user and ask which browser to use instead. Do not fall back to another browser on your own.

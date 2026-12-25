---
name: grilling
description: Grill the user relentlessly about a plan, decision, or idea, or test how well they know something. Use when the user wants to stress-test their thinking, wants to be able to explain something, or uses any 'grill' trigger phrases.
---

Pick the mode first. If the user wants to know, explain or present something that already exists, use **test mode** at the end of this file. If the user is still deciding something, use the rounds below.

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask *now* without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

Word each question so "yes" accepts your recommended answer.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a *later* round, not this one.

Finding *facts* is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. The *decisions* are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.

## Test mode

The user is being tested on facts, so the answers stay hidden until they reply. This replaces the round format and the recommended answers above.

- Look up the facts first and keep the source for each one. Do not show them to the user.
- Ask three to five numbered questions per round. Leave out the answer, any hint, and any fact that gives an answer away. Then stop and wait.
- After the user replies, mark each answer right, partly right or wrong. Give the correct answer with its source, and say what was missing.
- If the user asks for an answer before trying, ask once for a rough attempt. If they still want it, give it and count the question as missed.
- Ask missed questions again in a later round, worded differently.
- The test is done when the user has answered every question correctly without help. End with a list of what they missed the first time.

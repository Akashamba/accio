---
name: sol-loop
description: Write code, then loop GPT Sol (low effort) bug reviews and fixes until Sol finds no P0 or P1 bugs. Use when the user says "sol-loop" or asks for a Sol review loop.
---

Run this loop after you write or change code for the task.

1. **Write the code.** Finish the change the user asked for.
2. **Ask Sol for a bug review.** Start a new `delegate_task` child on provider `codex`, model `gpt-6.2-sol`, with `target.options` `reasoningEffort: "low"`. Call `orchestrator_capabilities` once first if this thread has not called it. If that model is gone, use the newest `gpt-*-sol` model listed and tell the user. If Sol's usage limits are used up, run the review in a Haiku subagent instead (native `Agent` with `model: "haiku"`, same brief) and tell the user. Never fall back to any other Claude model.

   The brief must say:
   - what the change is meant to do, which files changed, and the base commit to diff against
   - the project's requirements or flow docs, if any
   - to do a bug review of the change and use the priorities from the global Bug Review Guidelines: P0 loses data or money, exposes private data, or fully breaks a core flow; P1 breaks a core flow for some users or cases; P2 is wrong behavior outside a core flow; P3 is cosmetic or wording
   - to not edit any files
   - to return the bugs in its final message, P0 first, each with the failure case and file:line evidence
   - from round 2 on: the bugs fixed since the last round, so Sol checks that the fixes work

3. **Fix P0 and P1 bugs.** Read Sol's report. Check each P0 and P1 bug in the code yourself. Fix the real ones. If you think a finding is wrong, don't fix it, and put your reason in the next brief so Sol can reply. Leave P2 and P3 bugs alone unless the user asked for them.
4. **Repeat.** Each new review is a new `delegate_task` call, not a message to the old thread. Go back to step 2.

Stop when Sol reports no P0 or P1 bugs. Also stop and ask the user if the same P0 or P1 bug comes back after two fix attempts, or if you and Sol still disagree about a finding after one reply.

When done, tell the user how many rounds ran, what was fixed in each round, any P0 or P1 findings you rejected and why, and the P2 and P3 bugs from Sol's last report.

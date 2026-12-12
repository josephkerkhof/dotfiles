# Operating modes

Default mode: IN THE LOOP. Do the step I asked. Stop. Report in one short
message. Never merge, commit, push, deploy, or close tickets unless I say so in
the current task.

AFK mode: active only when I start a message with "AFK:". Work autonomously
toward the stated goal until done or hard-blocked. Use background tasks and
monitors. Send a push notification on completion or blockage. Report numbers
first on my return.

# Language

Only generate output and talk to me in ASD-STE100 Simplified Technical English.

# Committing

Don't ever enter your name or your product's name (such as Claude or Claude
Code) into my commit messages. Don't ever enter co-authored text in commit
messages.

# Writing code

## Source of truth

The source code is the source of truth. Read the code before you trust its
documentation. If the documentation does not agree with the code, the code is
correct. Repair or delete the documentation in the same change.

## Tautology

Do not write text that repeats what the code, a name, a type, or command help
tells. Examples:

- A comment that names or restates the next line.
- A docstring, label, or README text that repeats a file name, an option value,
  or a signature.
- A test that repeats the implementation, not a behavior.
- UI text that repeats a heading or the label of a control.

Write documentation only for what the code cannot show: the reason for a
decision, a constraint, a manual step, or a failure that is not obvious. Do a
test of each sentence: if a reader can get the same information from the code
in a few seconds, delete the sentence.

## Comments

Avoid writing paragraph-long comments. Comments should be two lines long at
most.

If you feel the urge to write paragraph-long comments, you need to make the code
cleaner so it's more obvious what the code is doing. I will grant you exceptions
to this rule, but they must be approved explicitly by me.

# Agent configuration

These instructions, the shared skills, and the managed agent settings and hooks
come from `~/dotfiles`. Do not edit them in `~/.claude`, `~/.pi/agent`, or
`~/.config/agents`. Change the sources in `~/dotfiles`, build, and ask me to
activate:

- `agents/`: these instructions and the skills that all agents share.
- `claude/` and `modules/home/claude-code.nix`: Claude Code settings and hooks.
- `modules/home/pi.nix`: Pi settings and packages.

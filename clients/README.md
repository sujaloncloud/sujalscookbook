# Client profiles

One folder per client: `clients/<slug>/DESIGN.md` (design language, Open Design format) and `clients/<slug>/client.md` (where their files live, name rule, banned items, reviewer notes).

Claude writes new profiles to `~/.claude/sujalscookbook/clients/<slug>/` on the machine that ran the carousel. To share one with the team, copy that folder here and commit it. Claude reads the local copy first, then this folder.

`_template/` holds the blank files Claude fills in.

# Bootstrap prompt — next Claude Code session (Punto 2)

## How to use

1. Create the folder for Punto 2 and copy the exam PDF + Punto 1's `PROMPTS.md` as reference:
   ```bash
   mkdir -p ~/Documents/Uni/3rdSemester/OS/Final/2
   cp ~/Documents/Uni/3rdSemester/OS/Final/1/Final.pdf ~/Documents/Uni/3rdSemester/OS/Final/2/
   cp ~/Documents/Uni/3rdSemester/OS/Final/1/PROMPTS.md ~/Documents/Uni/3rdSemester/OS/Final/2/PROMPTS_punto1_reference.md
   cd ~/Documents/Uni/3rdSemester/OS/Final/2
   claude
   ```

2. Paste the prompt below as the first message:

---

```
I'm Alejandro Urrego Giraldo, EIA student, working on Punto 2 of the OS final
(2026-1). The exam statement is in Final.pdf — read it and focus only on
point 2. Point 1 is already done in another session; PROMPTS_punto1_reference.md
shows the conventions I want you to follow for this one too:

- Plan-mode-first workflow. I run all AWS commands myself; you generate
  artifacts + docs.
- Log every turn (prompt + response) in PROMPTS.md, same "Turno N" format.
- Tell the teacher the AI tool is Claude Code (claude-opus-4-7) and that the
  CLI doesn't produce a shareable chat link, so PROMPTS.md is the evidence.
- Screenshots go in screenshots/ with numbered kebab-case names mapped to the
  exam sub-items (e.g. 01-..., 02-..., one per sub-item that requires
  evidence). Every capture must show the system clock; AWS captures must show
  the IAM username. You pre-wire the placeholders in the README — I just drop
  the PNGs in.
- README.md must be a self-contained summary the teacher can grade without
  opening anything else: header (student + AI tool + link to PROMPTS.md),
  one-paragraph summary, ASCII architecture diagram, file table, endpoints
  table, one section per sub-item (a, b, c, ...) with the relevant
  screenshot embedded, screenshot index table at the bottom, technical notes.

Run /init to create CLAUDE.md, then wait for my next instruction.
```

---

That's it. Once /init finishes, give Claude the next step (likely: enter plan mode and design the FastAPI + EC2 + S3 deployment).

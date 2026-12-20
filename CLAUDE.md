# plugin-boomdrive-alpha

plugin-boomdrive-alpha is the Boomdrive plugin `boomdrive-alpha`: the
person's own process, given as kinds and skills that a repository locks.
It gives the talk, `boomdrive-alpha/research@1`, with the skill for a
round in Crit, and the change kind, `boomdrive-alpha/change@1`, change@11's
statechart with plugin-openspec's change reader. It runs no program of a
tool, so it is a repository of its own, made from the plugin template
(`a-plugin-that-runs-its-tools-program-lives-in-the-tools-repository`).
Each part lies in the folder of the tool that reads it, `flume/`,
`sluice/` and `skills/`, and the plugin holds no manifest
(`a-plugin-gives-each-part-under-a-name-one-tool-owns`). It is designed,
not built: each folder holds only a `.gitkeep`.

## The design

The plugin's design is in Boom. Its narrative is
`how-a-task-systems-plugin-fills-flumes-change-seam`: `boom show
how-a-task-systems-plugin-fills-flumes-change-seam` gives it with each
claim that it includes, and `boom page
how-a-task-systems-plugin-fills-flumes-change-seam` serves it for a
person to read. Start from
`boomdrive-alphas-change-kind-is-change-11s-statechart-with-plugin-openspecs-change-reader`
and `the-persons-talk-process-is-the-boomdrive-alpha-plugins-research-kind`.
What this repository pins is
`a-plugin-ships-only-its-own-program-and-a-repository-pins-each-other-tool`:
the tools its own gate runs, and no other. Where this repository and Boom
disagree, Boom wins. The plugin's own work comes through Flume.

## The family

**The family.** This plugin works with the tools of the Boomdrive
family: sluice (the merge queue), flume (places and their agents),
Boomdrive (the runner), Rollway, timber, weir and boom. Each tool's
claims are in Boom, `boom query --repository <tool>`. Before designing
or fixing a behavior here, look at how the related tools do the same
thing, in their code and their claims: readiness, configuration,
credentials, retries, what a place is. Where two tools do one thing,
reconcile them into one design with one owner the others call or cite,
and say so in the design. Never fix one tool alone when the cause is
that the tools differ.

## Rules and decisions

The plugin's rules and decisions are claims in Boom, and nowhere else.
This repository keeps no decision records and no rule pages. Before you
change a file, read the claims that bind it:
`boom query --path plugin-boomdrive-alpha:<file>`.
`boom query --repository plugin-boomdrive-alpha` gives every claim that
stands for the plugin, and `boom search <words>` finds a claim by its
words. Only an accepted version binds work.

A design or a commit that relies on a claim names it. One that departs
from a claim names it and says why. Propose each new rule or decision
to Boom as a claim, with `boom propose`, naming its provenance. A change
to a rule or a decision is a new version of the claim that covers it,
which amends the version that it replaces. The claim stays proposed
until a person accepts it in Boom.

## Checks

Every tool runs through the shell, one command at a time:
`devenv shell -- <command>`, and every build, check and test through
sluice, `sluice exec main -- <command>`, which runs it in devenv's
environment
(`every-build-and-test-of-an-agent-counts-in-its-hosts-room`). moon
runs the checks, tagged by layer (`.moon/workspace.yml`).
`.config/sluice.toml` requires `#check-static` alone of every branch,
for the projects a candidate affects: no test runs in a gate (the user,
2026-12-03).

| tag | what | who requires it |
|---|---|---|
| `check-static` | the root's format (treefmt, shellcheck among its formatters), lint (statix over the Nix), commits (convco over each commit since the newest release tag) and licenses (each package manager's file the tree holds, tracked or not, of which it holds none) | main and `bolt/*` |
| `check-fast` | the same four, and a project's tests once it has some | no gate |

Run the gate's checks through sluice, so the agents on this host take
turns under its bound: once your work is committed, `sluice exec main`
for the gate's checks, and `sluice exec main -- moon run root:<task>`
for one task. Then submit. The one project is `root`, which
`.moon/workspace.yml` lists: a folder of the plugin's becomes a project
of its own once it holds code with checks of its own.
`sluice exec main -- moon run :#check-static` runs what the gate
requires (`every-build-and-test-of-an-agent-counts-in-its-hosts-room`).

## Commits

Stage by pathspec and commit the paths you wrote: `git add <paths>`, then
`git commit -m "<subject>" -- <paths>`. Never `-a`, never `add .`.
Conventional Commits subjects, scope the part of the tree touched; the
commit-msg hook refuses any other, and root:commits fails any the hook
did not see.

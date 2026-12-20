# plugin-template
Template for a Boomdrive plugin repository

## boomdrive-alpha

This repository is the Boomdrive plugin `boomdrive-alpha`, made from the
plugin template: the person's own process, given as kinds and skills
that a repository locks. It gives the talk, `boomdrive-alpha/research@1`,
with the skill for a round in Crit, and the change kind,
`boomdrive-alpha/change@1`, change@11's statechart with plugin-openspec's
change reader. Each part lies in the folder of the tool that reads it:
`flume/` for flume's kinds, `sluice/` for sluice's checks and `skills/`
for any agent's skills. Boom's narrative
`how-a-task-systems-plugin-fills-flumes-change-seam` explains the design,
with the claims that it includes, among them
`boomdrive-alphas-change-kind-is-change-11s-statechart-with-plugin-openspecs-change-reader`,
`the-persons-talk-process-is-the-boomdrive-alpha-plugins-research-kind`,
`a-plugin-ships-only-its-own-program-and-a-repository-pins-each-other-tool`
and `a-plugin-that-runs-its-tools-program-lives-in-the-tools-repository`.

**Status: designed, not built.** This repository holds the scaffold:
each folder holds only a `.gitkeep`, with no kind, check or skill yet.
The parts follow the plugin's claims in Boom.

## Working here

```sh
devenv shell -- moon run :#check-static   # what the gate requires
```

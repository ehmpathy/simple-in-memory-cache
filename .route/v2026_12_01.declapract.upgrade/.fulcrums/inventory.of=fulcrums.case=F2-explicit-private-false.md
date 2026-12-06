# F2 · explicit `"private": false` set by the route, not by the owner

## the fork

the upgrade backfilled `"private": true` (fail closed, by design). this package is public on github and published on npm.
- **(a) keep `"private": false`** (taken in stone 1): matches the repo's live visibility; next release publishes; next provision keeps the repo public
- **(b) revert to `"private": true`** and leave the opt-in to the owner: next `npm publish` refuses, next provision apply on `main` flips the public repo to private

## taken

(a). the evidence of the owner's intent is strong: the repo is `PUBLIC` (`gh repo view`), `0.5.1` is on npm, and `.publish-npm.yml` runs `npm publish --access public`. (b) would turn a long-public package private on merge.

## rework

clean. one line in `package.json`.

## confidence: 80%, why low

`rule.forbid.fail-open-publicity` (declapract-typescript-ehmpathy) reserves the public opt-in for the repo owner's hand: "a practice may not declare `"private": false` on an adopter's behalf". this route is not a practice, but it is not the owner either. the owner should confirm.

## where

`package.json` line 5.

## verdict

human ruled **(a) keep `"private": false`** (seed S2), as the repo owner's opt-in. grounds: public on npm at `0.5.1`; `.publish-npm.yml` runs `npm publish --access public`, which refuses `private: true`; provision reads any value but an explicit `false` as a private repo.

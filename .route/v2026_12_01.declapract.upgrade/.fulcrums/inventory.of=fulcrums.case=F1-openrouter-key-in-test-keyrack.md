# F1 · repair route for the inherited `OPENROUTER_API_KEY` test requirement

## the fork

acceptance cannot start: the mechanic role keyrack (`rhachet-roles-ehmpathy@1.45.2`) declares `OPENROUTER_API_KEY` under `env.test`, and the consumer's strict test keyrack inherits it. this library reads no credential.

- **(a) fill the key**: human runs `rhx keyrack set --owner ehmpath --key OPENROUTER_API_KEY --env test --vault <vault>`, and adds an org (or repo) secret so the ci keyrack firewall finds it. fast; feeds a credential the code under test never reads; every consumer repo pays the same cost
- **(b) fix upstream**: `rhachet-roles-ehmpathy` stops the declaration of a tool key under `env.test` (or rhachet scopes role keys away from the consumer's test keyrack). fixes the cause for every consumer; this route waits on an upstream release, then re-runs `rhx declapract.upgrade exec`
- **(c) local override**: edit `.agent/keyrack.yml` or set `mode: 'lenient'` in `jest.acceptance.prepare.ts`. rejected: both files are regenerated (by `rhachet init --keys` and the next declapract upgrade), so the patch quiets the symptom and dies on the next install

## taken

best guess: **(a) now to unblock, (b) caught as a dream for upstream**. the key likely exists in the org already (`ahbode.prep.OPENROUTER_API_KEY` is filled for a peer org), so (a) is one command for a human. (b) is the cause fix, but it lives in another repo.

## rework

clean. (a) changes no file in this repo; if the human prefers (b) alone, this route waits and no code here changes.

## confidence: 70%, why low

- i cannot see whether the org already intends this key to be a shared test credential (then (a) is the design, not a stopgap)
- i cannot tell whether the ci firewall fails or skips an absent declared key until a pr runs

## where

- `node_modules/rhachet-roles-ehmpathy/dist/domain.roles/mechanic/keyrack.yml` (`env.test`)
- `.agent/keyrack.yml` (`extends`)
- `jest.acceptance.prepare.ts` (`mode: 'strict'`)

## verdict

human ruled **(c) local lenient override** (seed S1), over the best guess (a). applied: `jest.acceptance.prepare.ts` → `mode: 'lenient'`. bound: `useKeyrack` forces `strict` for an aws consumer regardless, so fail-fast stays for aws keys. known cost: a later declapract upgrade may restore `strict`; the upstream dream removes the need.

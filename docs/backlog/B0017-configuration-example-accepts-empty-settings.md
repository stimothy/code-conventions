---
id: "B0017"
area: Conventions
summary: "The good example of Configuration accepts an empty address and an empty, zero or negative timeout, which is what a copy of the committed `.env.example` gives."
priority: C3
foundBy: Recruit
createdAt: 2026-12-22T18:28:04Z
---

# Configuration's example accepts empty settings

## Impact

The convention says that a missing or malformed setting is found where it is read. Code written like its example starts with an empty database address and a session timeout of zero.

## Details

In the good example of [Configuration](../../conventions/general/configuration.md#read-configuration-in-one-place), `readConfiguration` refuses only a setting that is `undefined` and a timeout that is not a whole number. An empty string is not `undefined`, and `Number("")` is 0, which is a whole number. The first section recommends a committed `.env.example` with empty values, so a copy of it gives exactly these. A negative timeout passes too.

A first-time user met this while trying the conventions, all three reviewers of the final review found it, and it was run under Node.

## Proposed fix

Refuse an empty address and a timeout that is not above zero in the example. No rule changes, so this is a `docs:` change with `release:patch`.

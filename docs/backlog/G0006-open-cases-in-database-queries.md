---
id: "G0006"
area: Conventions
summary: Queries leaves open whether an ORM is preferred over another structured layer with bound values, how a raw query handles parts that cannot be bound, and whether it covers databases that are not SQL.
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-21T22:07:21Z
---

# Open cases in database queries

## Impact

The cases are narrow, and a careful reader of [Queries](../../conventions/databases/queries.md) copes, but two agents can answer them differently.

## Details

A review of the conventions that the Commander asked for confirmed this, and a fresh Assayer validated it. By D0042 each point below is settled by the chain of command, and the study [S0002](../study/S0002-close-the-open-points-of-the-conventions.md) says how.

- **An ORM against bound SQL.** Queries already counts a layer such as PDO as structured when it is used with prepared statements and bound values. It is not said whether an ORM is preferred over such a layer, as also Dapper or JDBC, when a project has both.
- **Parts that cannot be bound.** It is not said how a raw query handles a part that cannot be bound, such as a sort column the user chose.
- **Databases that are not SQL.** It is not said whether the convention covers document, key-value and other databases.

## Proposed fix

Each point is answered as the study S0002 sets out, and the answer is then written into the convention and recorded as a decision. The options were:

- **An ORM against bound SQL.** The ORM is preferred where the project has one; or the two structured ways rank equally.
- **Parts that cannot be bound.** Check it against a fixed list of allowed values; or another rule.
- **Databases that are not SQL.** It covers every database; or SQL databases only.

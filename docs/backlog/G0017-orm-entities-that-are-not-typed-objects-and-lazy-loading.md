---
id: "G0017"
area: Conventions
summary: "The conventions do not say what holds for an ORM entity that declares no typed properties, such as an Eloquent model, or whether reading a lazily loaded relation outside the repository layer counts as calling the data layer."
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-22T07:51:12Z
---

# ORM entities that are not typed objects, and lazy loading

## Impact

A Laravel project cannot tell whether its models are domain objects that every backend layer may import. In any project with an ORM that loads lazily, a service that reads a relation runs a query outside the repository layer, and the conventions do not say whether that is allowed.

## Details

[D0051](../decisions/2026-12-22.md#d0051-boundaries-in-architecture) calls an ORM entity a domain object where it is a typed object as Data objects asks, with typed, named properties. An Eloquent model declares no properties and keeps its data in an array of attributes, so it does not meet that, and the decision says nothing more about it. The same decision lets only the repository layer call the ORM's client, and names the context or session, a query that has not run, and the query and persistence methods of an active-record entity. It does not say whether reading a relation that the ORM loads on first use counts.

## Proposed fix

For the first point, either a model with declared and documented properties counts as typed, or such models stay behind the repository, which the open question Q0012 also touches. For the second, either relations are loaded in the repository before the entity leaves it, or lazy reads are accepted in services. Both ask a project to change code, so both are breaking.

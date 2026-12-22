---
id: "G0001"
area: Conventions
summary: Architecture leaves open where layers sit, how far the boundary rules reach, and what the frontend and the backend may share.
priority: C3
foundBy: Proofmaster
createdAt: 2026-12-21T22:07:21Z
---

# Layers and boundaries in architecture

## Impact

Two agents that follow [Architecture](../../conventions/general/architecture.md) and [Directories](../../conventions/general/directories.md) can lay out the same project differently and draw its import boundaries differently.

## Details

A review of the conventions that the Commander asked for confirmed this, and a fresh Assayer validated it. By D0042 each point below is settled by the chain of command, and the study [S0002](../study/S0002-close-the-open-points-of-the-conventions.md) says how.

- **Where layers sit.** `architecture.md` applies its boundaries "to the layers inside a topic", but no convention says that layers live inside each topic, and the decision ledger records no such reading. `directories.md` already rules out top-level folders by kind.
- **Boundaries between subtopics.** After a topic is split into subtopics, it is not said whether "the public way in" and "no circles" hold between those subtopics.
- **What a topic exposes.** In TypeScript and JavaScript a file must export what its own topic uses, so "deliberately exposes" has no means in the language.
- **Adapters and DTOs in the layers.** It is not said which layer holds the adapters for outside services other than storage, such as a payment provider, or whether controllers may call them. DTOs are not named beside domain objects as importable by every layer.
- **ORM entities.** It is not said whether an ORM entity is a domain object that every layer may import, or part of the data layer that repositories map away. The example in [Queries](../../conventions/databases/queries.md) returns the entity directly.
- **Shared enums and constants.** It is not said whether the frontend and the backend may share enums and constants as well as DTOs.
- **Screen code that runs on the server.** The Commander's last answer in D0030 implies that screen code is frontend wherever it runs, but the convention does not say it.

## Proposed fix

Each point is answered as the study S0002 sets out, and the answer is then written into the convention and recorded as a decision. The options were:

- **Where layers sit.** State that layers sit inside each topic, as files or as subfolders; or allow folders by layer at a named level; or confirm the present reading as it stands.
- **Boundaries between subtopics.** At every level; or only between top-level topics; or only where a split was meant as a boundary.
- **What a topic exposes.** One entry file per topic; or the boundary tool's configuration defines what is exposed; or leave it to each project.
- **Adapters and DTOs in the layers.** Place those adapters, such as reached only from services, and name DTOs as importable by every layer; or leave both to judgment and say so.
- **ORM entities.** Entities are domain objects; or entities stay in the data layer and repositories map them; or leave it to the project.
- **Shared enums and constants.** Yes, in the shared place Architecture already names; or no, DTOs only.
- **Screen code that runs on the server.** Say so in the convention; or state another reading.

---
id: "G0009"
area: Conventions
summary: The example in the web-app testing convention renders a frontend component with the `Invoice` domain object of the backend examples, under the name Architecture uses for a shared DTO.
priority: C4
foundBy: Assayer
createdAt: 2026-12-21T22:18:32Z
---

# Frontend test example uses a backend domain object

## Impact

A reader can take the example in [Testing](../../conventions/web-apps/testing.md) as frontend code that uses a backend domain object, which [Architecture](../../conventions/general/architecture.md) rules out.

## Details

The example renders a component named `InvoiceSummary` from `./invoice-summary`, which is the name and file Architecture gives to the DTO that the frontend and the backend share. It builds its data with `new Invoice({ totalInCents: 5000 })`, exactly as the backend examples in the general testing convention build the domain object. The Assayer that validated the review of the conventions noticed it, and the Forgemaster that fixed the plain findings confirmed it and left it, because a rename alone does not remove the clash.

## Proposed fix

Rename the component and render it from the shared DTO as a plain object, or give the frontend a type of its own. Which of the two fits depends on what the frontend and the backend may share, which G0001 leaves open, so this is best fixed with it.

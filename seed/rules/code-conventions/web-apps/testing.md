---
paths:
  - "**/*.{test,spec}.{js,jsx,ts,tsx,mjs,cjs}"
  - "**/__tests__/**"
  - "**/*.{jsx,tsx,vue,svelte,astro}"
  - "**/*.component.{ts,js,html}"
---

# Testing

How tests of a web app render the DOM, in React, Angular and similar frameworks. [Testing](../general/testing.md) and [Test structure](../general/test-structure.md) in the general conventions cover tests of every kind.

## Group DOM rendering in tests

Think about the time and memory that rendering the DOM takes in tests. Group DOM rendering where possible, without sacrificing the quality of the tests: render once per test, and put every check on that rendered state in the same test. Do not share one render between tests.

Every DOM that a test renders takes time to build and memory to hold, so grouping the rendering saves both. A render of its own keeps each test independent of the others. [Value quality and weigh the cost of a test](../general/testing.md#value-quality-and-weigh-the-cost-of-a-test) asks for the same care with every test.

The examples are in React with TypeScript, and use the test runner [Jest](https://jestjs.io/) with [React Testing Library](https://testing-library.com/docs/react-testing-library/intro/) and [jest-dom](https://github.com/testing-library/jest-dom). In the bad version, two tests render the same state to check one thing each.

Good:

```tsx
import { render, screen } from "@testing-library/react";

import { Invoice } from "./invoice";
import { InvoiceSummary } from "./invoice-summary";

test("an unpaid invoice shows the amount due and can be paid", (): void => {
  const invoice = new Invoice({ totalInCents: 5000 });

  render(<InvoiceSummary invoice={invoice} />);

  expect(screen.getByText("Amount due: $50.00")).toBeVisible();
  expect(screen.getByRole("button", { name: "Pay" })).toBeEnabled();
});
```

Bad:

```tsx
import { render, screen } from "@testing-library/react";

import { Invoice } from "./invoice";
import { InvoiceSummary } from "./invoice-summary";

test("an unpaid invoice shows the amount due", (): void => {
  const invoice = new Invoice({ totalInCents: 5000 });

  render(<InvoiceSummary invoice={invoice} />);

  expect(screen.getByText("Amount due: $50.00")).toBeVisible();
});

test("an unpaid invoice can be paid", (): void => {
  const invoice = new Invoice({ totalInCents: 5000 });

  render(<InvoiceSummary invoice={invoice} />);

  expect(screen.getByRole("button", { name: "Pay" })).toBeEnabled();
});
```

# Testing

How tests are used to write code, and how a test is laid out.

## Work by TDD principles

Work by the principles of test-driven development (TDD): let a test lead each piece of code. Repeat these three steps, a small piece at a time:

1. Write a test for what the code should do next, and see it fail.
2. Write just enough code to make the test pass.
3. Refactor, which means improving the code without changing what it does, and keep the tests passing.

A test written first makes you decide what the code should do before you write it. Seeing it fail shows that it can catch the mistake it is meant to catch. Small steps make the cause of a failure easy to find, and passing tests make it safe to improve the code.

## Write tests in the AAA format

Write each test in the arrange, act, assert (AAA) format, with its three parts in this order:

1. **Arrange:** set up what the test needs.
2. **Act:** run the behavior being tested.
3. **Assert:** check that the result is what it should be.

Separate the parts with a blank line, and do not mark them with comments.

When every test has the same shape, a reader sees at once what it starts from, what it does and what it expects. That also makes it easier to tell what went wrong when it fails. Blank lines are enough to show the parts, and comments would only repeat the same three words in every test.

The examples use the `test` and `expect` functions of the test runner [Jest](https://jestjs.io/). In the bad version, the test asserts before it acts, goes back to arranging after that, and does not separate its parts.

Good, in TypeScript:

```typescript
import { Invoice } from "./invoice";
import { Payment } from "./payment";

test("a payment lowers the amount due on an invoice", () => {
  const invoice = new Invoice({ totalInCents: 5000 });
  const payment = new Payment({ amountInCents: 2000 });

  invoice.recordPayment(payment);

  expect(invoice.amountDueInCents()).toBe(3000);
});
```

Bad:

```typescript
import { Invoice } from "./invoice";
import { Payment } from "./payment";

test("a payment lowers the amount due on an invoice", () => {
  const invoice = new Invoice({ totalInCents: 5000 });
  expect(invoice.amountDueInCents()).toBe(5000);
  const payment = new Payment({ amountInCents: 2000 });
  invoice.recordPayment(payment);
  expect(invoice.amountDueInCents()).toBe(3000);
});
```

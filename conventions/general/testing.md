# Testing

How tests are used to write code, how a test is laid out and kept clear with helpers, and which tests to write. It also covers how much of the code the tests should run, and what to do when a test or another check fails.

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

Only in a test that expects an error may act and assert be one step. Arrange is still separated from it by a blank line.

When every test has the same shape, a reader sees at once what it starts from, what it does and what it expects. That also makes it easier to tell what went wrong when it fails. Blank lines are enough to show the parts, and comments would only repeat the same three words in every test. For an expected error, most test tools run the behavior inside the check, so that they can catch the error.

The examples use the `test` and `expect` functions of the test runner [Jest](https://jestjs.io/). In the bad version, the test asserts before it acts, goes back to arranging after that, and does not separate its parts.

Good, in TypeScript:

```typescript
import { Invoice } from "./invoice";
import { Payment } from "./payment";

test("a payment lowers the amount due on an invoice", (): void => {
  const invoice = new Invoice({ totalInCents: 5000 });
  const payment = new Payment({ amountInCents: 2000 });

  invoice.recordPayment(payment);

  expect(invoice.amountDueInCents()).toBe(3000);
});
```

Good, in a test that expects an error:

```typescript
import { Invoice } from "./invoice";
import { OverpaymentError } from "./overpayment-error";
import { Payment } from "./payment";

test("a payment above the amount due is refused", (): void => {
  const invoice = new Invoice({ totalInCents: 5000 });
  const oversizedPayment = new Payment({ amountInCents: 6000 });

  expect((): void => invoice.recordPayment(oversizedPayment)).toThrow(OverpaymentError);
});
```

Bad:

```typescript
import { Invoice } from "./invoice";
import { Payment } from "./payment";

test("a payment lowers the amount due on an invoice", (): void => {
  const invoice = new Invoice({ totalInCents: 5000 });
  expect(invoice.amountDueInCents()).toBe(5000);
  const payment = new Payment({ amountInCents: 2000 });
  invoice.recordPayment(payment);
  expect(invoice.amountDueInCents()).toBe(3000);
});
```

## Lean on well-named private helpers

Lean on private helpers where possible to take the noise out of a test, and name them very well. A private helper belongs to one test file.

A reader of the test then sees at once what it is about. The name of a helper tells what it does, so the reader need not go through all the setup to know.

[Naming](naming.md#let-code-carry-its-own-meaning) says how a name carries meaning, and [File layout](file-layout.md#order-the-contents-of-a-file) puts private functions last in the file.

In the good version, the name of the helper says the one thing about the customer that matters to the test. In the bad version, that is lost among the details of the setup.

Good, in TypeScript:

```typescript
import { Address } from "./address";
import { Customer } from "./customer";
import { Invoice } from "./invoice";

test("a customer with an overdue invoice cannot order on credit", (): void => {
  const customer: Customer = customerWithOverdueInvoice();

  const canOrder: boolean = customer.canOrderOnCredit();

  expect(canOrder).toBe(false);
});

function customerWithOverdueInvoice(): Customer {
  const address = new Address({ street: "1 Main Street", city: "Springfield" });
  const customer = new Customer({ name: "Alex Smith", address });
  const invoice = new Invoice({ totalInCents: 5000 });
  invoice.setDueDate(new Date("2020-01-31"));
  customer.addInvoice(invoice);

  return customer;
}
```

Bad:

```typescript
import { Address } from "./address";
import { Customer } from "./customer";
import { Invoice } from "./invoice";

test("a customer with an overdue invoice cannot order on credit", (): void => {
  const address = new Address({ street: "1 Main Street", city: "Springfield" });
  const customer = new Customer({ name: "Alex Smith", address });
  const invoice = new Invoice({ totalInCents: 5000 });
  invoice.setDueDate(new Date("2020-01-31"));
  customer.addInvoice(invoice);

  const canOrder: boolean = customer.canOrderOnCredit();

  expect(canOrder).toBe(false);
});
```

## Share helpers for common objects

Create shared test helpers for common objects that are used throughout many tests, such as a product with a name and a price.

File a shared helper by its topic, such as with the code for products, and not in a grab bag such as `helpers/`, as [Directories](directories.md#organize-directories-by-major-topic) says.

A shared helper saves each test the overhead of creating common objects.

## Follow the testing pyramid

Choose for each test the kind that fits what it tests, and follow the testing pyramid: more unit tests than integration tests, and more integration tests than end-to-end tests.

- **Unit test:** tests one piece of code, and mocks what it is not explicitly trying to test.
- **Integration test:** tests the [edges](architecture.md#focus-on-plug-and-play-ports) of the code, such as databases and caches, and does not mock them.
- **End-to-end test:** tests a full flow.

Where the code has a [port](architecture.md#focus-on-plug-and-play-ports), a mock can plug into it.

A unit test is quick to run, and its failure points to one piece of code, so the pyramid has the most of them. A mock cannot show that the code works with the real database, so an integration test uses the real one. An end-to-end test shows that the parts work together, but it is the slowest, and its failure can come from anywhere in the flow.

In the examples, the unit test is about adding up amounts, so it mocks where they come from. The integration test is about reading them from the database, so it uses a real one: `testDatabase` connects to a database that starts empty.

Good, a unit test in TypeScript:

```typescript
import { totalDueInCents } from "./total-due";
import { UnpaidInvoices } from "./unpaid-invoices";

test("the total due adds up all unpaid invoices", async (): Promise<void> => {
  const unpaidInvoices: UnpaidInvoices = {
    amountsInCents: jest.fn(async (): Promise<number[]> => [5000, 2000]),
  };

  const totalDue: number = await totalDueInCents(unpaidInvoices);

  expect(totalDue).toBe(7000);
});
```

Good, an integration test:

```typescript
import { Invoice } from "./invoice";
import { SqlUnpaidInvoices } from "./sql-unpaid-invoices";
import { testDatabase } from "./test-database";

test("the amount of an unpaid invoice is read from the database", async (): Promise<void> => {
  const unpaidInvoices = new SqlUnpaidInvoices(testDatabase);
  const invoice = new Invoice({ totalInCents: 5000 });
  await testDatabase.insertInvoice(invoice);

  const amounts: number[] = await unpaidInvoices.amountsInCents();

  expect(amounts).toEqual([5000]);
});
```

## Make every test merit its existence

Write a test only when it merits its existence. Do not create one just to create a test, especially if a test somewhere else already covers what needs to be tested.

A test that adds nothing still has to be run, read and kept up to date. When two tests cover the same thing, one change to the code can mean changing both.

This fits with [TDD](#work-by-tdd-principles): the test that leads the next piece of code checks something the code does not do yet.

## Value quality and weigh the cost of a test

Value the quality of a test: test and assert what should be tested. Focus also on the memory and CPU time that adding the test brings.

A test that does not assert what matters passes even when the code is wrong. The memory and CPU time of a test are spent again every time the tests run, so they add up.

## Focus on 80% code coverage

Focus on 80% code coverage as the mark to meet, for the project as a whole. Code coverage is the share of the code that runs when the tests run.

Code that no test runs can break without a test noticing, and a mark shows when too much of the project is left untested. Coverage shows only that code ran, not that a test checked what it did. A test written only to raise the number therefore does not [merit its existence](#make-every-test-merit-its-existence).

## Never weaken a check to get past a failure

Never weaken, skip or change a test or another check to get past a failure. Change the code so that it passes. Only when the failure really lies in how the test or check itself is written, fix the test or check instead.

Never decide alone to weaken or skip a check. If you think it is needed, present it to the Commander, the human who leads the project, who gives or refuses permission. Fixing a test or check that is written wrong needs no permission, as long as the fix does not weaken or skip it.

Weakening a check includes loosening what a test asserts, turning off a lint rule, and lowering the [coverage mark](#focus-on-80-code-coverage) or leaving code out of the count to meet it.

Changing a test because the code should now do something else is not getting past a failure. The changed test then leads the code, as in [TDD](#work-by-tdd-principles).

The checks are there to keep the quality in the code. A check that is weakened to let a failure through leaves the problem in place and no longer catches the next one.

In the examples, a test fails because `reduce` throws an error for an empty list when it has no starting value. The good version gives it one in the code. The bad version skips the test.

Good, in TypeScript:

```typescript
/** Adds up the amounts that a customer still owes. */
export function totalOwedInCents(amountsInCents: number[]): number {
  return amountsInCents.reduce((total: number, amount: number): number => total + amount, 0);
}
```

Bad:

```typescript
test.skip("a customer without unpaid invoices owes nothing", (): void => {
  const amountsInCents: number[] = [];

  const totalOwed: number = totalOwedInCents(amountsInCents);

  expect(totalOwed).toBe(0);
});
```

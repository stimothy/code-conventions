---
id: "B0016"
area: Conventions
summary: "The examples of Error handling miss a service that cannot be reached, paste a value from the request into a URL, and call an outside service without a port."
priority: C3
foundBy: Raider
createdAt: 2026-12-22T18:28:04Z
---

# Error handling's examples are wrong in three places

## Impact

An agent copies the examples. Code written like the good example answers a customer with a server error where the example promises a clear message, and lets a value from a request choose another address of the outside service.

## Details

The final review of the series that closed the open points of the conventions found three faults in the examples of [Error handling](../../conventions/general/error-handling.md), and a fresh Assayer confirmed each. The first two were run under Node.

- **A service that cannot be reached.** The good `loadExchangeRate` says in its docblock that it throws `ExchangeRateUnavailableError` if the exchange rate service cannot be reached. It throws that error only when the service answers with an error status. When the service cannot be reached, `fetch` rejects with a `TypeError`, which the docblock does not name and the controller example does not turn into its answer.
- **A value from the request in a URL.** The same example puts `currency` into the URL as it came. A value such as `../../admin/flush?x=` reaches another address of the service.
- **No port.** The service in the bad example of the second section calls `loadExchangeRate`, an outside service, directly, and the controller answers with domain objects. [Architecture](../../conventions/general/architecture.md) asks for a port and for shared data types there. The example is the bad one, but it is bad for another reason than these.

## Proposed fix

Catch the rejection of `fetch` and throw `ExchangeRateUnavailableError` with it as the cause, encode the value before it goes into the URL, and reach the outside service through a port in the service example. No rule changes, so this is a `docs:` change with `release:patch`.

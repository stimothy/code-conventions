# Types

How code states the types of its variables.

## Be explicit about types

Where possible, avoid `mixed`, `auto` and `any` types, and be explicit about the type of a variable. Variables here include parameters, properties and return values.

- **`mixed`**, as in PHP, accepts a value of every type.
- **`any`**, as in TypeScript, accepts a value of every type and turns off type checking for it.
- **`auto`**, as in C++, leaves the type for the compiler to work out, so the code does not show it.

Their counterparts in other languages count too.

An explicit type tells the reader what a variable holds, without searching the code for where its value comes from. With `mixed` and `any`, tools also cannot tell that a value of the wrong type is passed in, so the mistake is easily missed until the code runs.

[Data objects](data-objects.md#use-typed-objects-not-associative-arrays) says how to give domain objects and DTOs a type.

In the good version, the signature says that `reminderDate` takes a date and returns one. In the bad version, a call that passes the invoice number instead goes unnoticed.

Good, in TypeScript:

```typescript
/** Works out when to remind a customer of an invoice that is still unpaid. */
export function reminderDate(dueDate: Date): Date {
  // ...
}
```

Bad:

```typescript
/** Works out when to remind a customer of an invoice that is still unpaid. */
export function reminderDate(dueDate: any): any {
  // ...
}
```

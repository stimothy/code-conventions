# Naming

How names and well-scoped functions make code explain itself.

## Let code carry its own meaning

Write code that carries its own meaning: choose good names, and give each function a clear scope and a good name. Do not lean on a comment where an appropriate name could do the job.

A name is read everywhere it is used, but a comment is read only where it stands. A comment can also fall out of date when the code changes, and then it misleads. A function with a clear scope is easy to name, because the name can say all that it does.

This does not replace the docblocks that [Docblocks](docblocks.md) asks for on everything public or exported.

Good:

```text
function is_overdue(invoice)
    return invoice.due_date < today() and not invoice.is_paid

if is_overdue(invoice)
    send_reminder(invoice)
```

Bad:

```text
// check whether the invoice is overdue
if data.date < today() and not data.flag
    process(data) // send a reminder
```

## Use the word, not an abbreviation

Avoid abbreviations in names and use the word instead. An abbreviation that is well known, such as `id` or `src`, is fine.

A reader has to guess what an uncommon abbreviation stands for, and can guess wrong. A well-known one needs no guessing.

Good:

```text
grassBlock
```

Bad:

```text
grassBlk
```

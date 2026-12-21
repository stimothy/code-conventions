# Directories

How files are organized into directories.

## Organize directories by major topic

Organize directories by major topic, and avoid grab-bag directories. A grab bag is a directory whose files have no topic in common. Classic examples are `utils/`, `helpers/`, `common/` and `misc/`.

A directory named after its topic tells the reader what is in it and where a new file belongs. A grab bag tells them neither, and because anything fits in it, it keeps collecting unrelated files.

Good:

```text
src/
  billing/
    invoice.ts
    sales-tax.ts
  shipping/
    address-label.ts
    parcel.ts
```

Bad:

```text
src/
  billing/
    invoice.ts
  shipping/
    parcel.ts
  utils/
    address-label.ts
    sales-tax.ts
```

## Split a topic that grows too big

Avoid directories whose number of files grows without bound. When a topic grows too big, split the files in its directory into subdirectories by the major subtopics of that topic. Do the same in each subdirectory, and so on at every level.

At about 10 files in a directory, check whether the topic has clear subtopics, and split it if it does. The number is a prompt to look, not a limit: ten files that really are one topic can stay together.

Some directories are exceptions, because they hold a series that is meant to keep growing, such as database migrations or the daily ledgers of a decision log. Leave such a series together.

A directory with too many files is hard to scan, and the files that belong together are lost among the rest. After a split, each level shows a few subtopics to choose from, and the reader opens only the one they need. Without a number to prompt a look, a split is easily put off forever, but a hard limit would force artificial splits. The files of a series are all of one kind and are found by their date or number, so there are no subtopics to split them by.

In the example, `...` stands for files left out to keep it short. In the bad version, `billing/` is well past 10 files and has clear subtopics. The good version splits it into invoices and payments. Payments alone still had more than 10 files, with refunds as a clear subtopic, so refunds have a subdirectory of their own.

Good, after the split:

```text
billing/
  invoices/
    invoice.ts
    invoice-reminder.ts
    ...
  payments/
    card-payment.ts
    payment-receipt.ts
    ...
    refunds/
      refund.ts
      refund-approval.ts
      ...
```

Bad, before the split:

```text
billing/
  card-payment.ts
  invoice.ts
  invoice-reminder.ts
  payment-receipt.ts
  refund.ts
  refund-approval.ts
  ...
```

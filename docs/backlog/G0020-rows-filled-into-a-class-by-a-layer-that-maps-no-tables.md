---
id: "G0020"
area: Conventions
summary: "The conventions do not say whether a row that a layer such as PDO fills into a class the project declares, as with `PDO::FETCH_CLASS`, counts as checked, and the definition of such a layer in Queries suggests that it cannot fill a class at all."
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-22T08:09:42Z
---

# Rows filled into a class by a layer that maps no tables

## Impact

A PHP project that reads rows with PDO cannot tell whether its adapter must check each row by hand. An agent may skip the check where it is needed, or add one that the conventions do not ask for.

## Details

[Queries](../../conventions/databases/queries.md#focus-on-structured-data-access) defines another structured data access layer as "a library that gives queries a fixed structure without mapping tables to classes, such as PDO for PHP". That is true of tables, but `PDO::FETCH_CLASS` fills a class the project declares from the columns of a result. [Data objects](../../conventions/general/data-objects.md#use-typed-objects-not-associative-arrays) and Queries say, by D0047, that a mapping the project declares is the check of a row, and that a row handed over untyped, or typed only by a cast or a generic, is checked by its adapter. A class filled by `PDO::FETCH_CLASS` sits between the two: the project declares the class, but nothing checks that each column is there and of the right type. What is wanted is a sentence that says which side it falls on, and a definition that does not suggest PDO returns only arrays.

## Proposed fix

Say in Queries that such a layer does not map tables to classes or write the SQL, though it can fill a declared class from a result, and say in the paragraph on rows whether that counts as a declared mapping. Treating it as unchecked, so that the adapter checks it, is the reading closest to D0047, which asks that the data has every property the object needs, each of the right type. Either answer is breaking for a project that read it the other way.

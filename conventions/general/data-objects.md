# Data objects

How code represents domain objects and DTOs.

## Use typed objects, not associative arrays

Represent domain objects and DTOs as typed objects, not as associative arrays. Focus on typed, named properties rather than arrays of mixed values.

- **Domain object:** an object that represents something the software is about, such as an invoice or a parcel.
- **DTO (data transfer object):** an object that carries data from one part of a system to another.

In a language without classes, use its own typed equivalent, such as a struct, a record or a typed interface. The equivalents of an associative array in other languages count as one too, such as a dictionary, a map or an untyped object.

Data from outside, such as JSON, form input and database rows, often arrives as an associative array. Turn it into a typed object as soon as it enters your code.

A typed object says in one place which properties there are and what type each one has, so readers, editors and tools can rely on it. An associative array says neither: a reader has to search the code for its keys, and a misspelled key or a wrong type is easily missed until the code runs. When outside data is turned into an object right away, the untyped version never travels further into the code.

In the good version, `Parcel` tells what `parcelLabel` can use. In the bad version, nothing in the signature does.

Good, in PHP:

```php
/** A package that a customer has handed in for delivery. */
class Parcel
{
    /** Registers a parcel after it has been weighed at the counter. */
    public function __construct(
        /** The person the parcel is delivered to, as written on the package. */
        public string $recipientName,
        /** The weight with the packaging included. */
        public int $weightInGrams,
    ) {
    }
}

/** Writes the text that the courier reads on the outside of a parcel. */
function parcelLabel(Parcel $parcel): string
{
    return "{$parcel->recipientName}, {$parcel->weightInGrams} g";
}

$parcel = new Parcel(recipientName: 'Ada Lovelace', weightInGrams: 1200);
$label = parcelLabel($parcel);
```

Bad:

```php
/** Writes the text that the courier reads on the outside of a parcel. */
function parcelLabel(array $parcel): string
{
    return "{$parcel['recipientName']}, {$parcel['weightInGrams']} g";
}

$parcel = ['recipientName' => 'Ada Lovelace', 'weightInGrams' => 1200];
$label = parcelLabel($parcel);
```

---
paths:
  - "**/*.{ts,tsx,mts,cts,js,jsx,mjs,cjs,vue,svelte,astro,php,py,rb,go,rs,java,kt,kts,groovy,scala,cs,fs,fsx,vb,swift,dart,c,h,cc,cpp,cxx,hh,hpp,hxx,m,mm,zig,hs,clj,ex,exs,erl,ml,lua,pl,r,jl,gd,sh,bash,zsh,ps1,sql}"
---

# Data objects

How code represents domain objects and DTOs.

## Use typed objects, not associative arrays

Represent domain objects and DTOs as typed objects, not as associative arrays. Focus on typed, named properties rather than arrays of mixed values.

- **Domain object:** an object that represents something the software is about, such as an invoice or a parcel.
- **DTO (data transfer object):** an object that carries data from one part of a system to another.

Any typed form that the language offers is fine, such as a class, a typed interface, a struct or a record. The equivalents of an associative array in other languages count as one too, such as a dictionary, a map or an untyped object.

Data from outside, such as JSON, form input and database rows, often arrives as an associative array. Turn it into a typed object as soon as it enters your code.

A typed object says in one place which properties there are and what type each one has, so readers, editors and tools can rely on it. An associative array says neither: a reader has to search the code for its keys, and a misspelled key or a wrong type is easily missed until the code runs. When outside data is turned into an object right away, the untyped version never travels further into the code.

In the good version, `Parcel` tells what `parcelLabel` can use. In the bad version, nothing in the signature does.

Good, in PHP:

```php
/** A package that a customer has handed in for delivery. */
class Parcel
{
    /** Describes a parcel as it was weighed at the counter. */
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

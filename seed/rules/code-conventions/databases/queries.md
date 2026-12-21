---
paths:
  - "**/*.{ts,tsx,mts,cts,js,jsx,mjs,cjs,vue,svelte,astro,php,py,rb,go,rs,java,kt,kts,groovy,scala,cs,fs,fsx,vb,swift,dart,c,h,cc,cpp,cxx,hh,hpp,hxx,m,mm,zig,hs,clj,ex,exs,erl,ml,lua,pl,r,jl,gd,sh,bash,zsh,ps1,sql}"
---

# Queries

How code queries a database, in any language.

## Focus on structured data access

Focus on querying a database through an ORM, an entity framework or another structured data access layer, rather than writing raw queries.

- **ORM (object-relational mapper):** a library that maps database tables to classes and rows to objects, and writes the SQL for you, such as Hibernate for Java.
- **Entity framework:** an ORM built around entities, the classes that describe the data your software stores, such as Entity Framework for .NET.
- **Other structured data access layer:** a library that gives queries a fixed structure without mapping tables to classes, such as PDO for PHP. PDO still takes SQL text, so it counts as structured when it is used with prepared statements and bound values: the SQL holds placeholders, and the values are passed separately.
- **Raw query:** SQL text that goes to the database without such a layer or past it, such as through the raw SQL method of an ORM.

A raw query is fine when the structured way cannot do it well, such as for a complex report. Always bind its values, and never paste them into the SQL text.

A database is outside your own code, so the structured layer belongs in the adapter behind a [port](../general/architecture.md#focus-on-plug-and-play-ports). If the layer returns rows as associative arrays, the adapter turns them into [typed objects](../general/data-objects.md#use-typed-objects-not-associative-arrays).

A structured layer handles the values in every query in the same way, so that each query does not have to get it right by itself. A value that is pasted into the SQL text becomes part of the query. When it comes from user input, that input can change what the query does, which is called SQL injection. Even a harmless value, such as a name with an apostrophe, can break the query.

The examples are in C# with Entity Framework Core, and `ShopContext` is the project's `DbContext`. In the good version, Entity Framework writes the SQL and passes `city` as a parameter. In the bad version, a raw query does what Entity Framework can do well, and `city` becomes part of the SQL text, so a user who types `' OR '1'='1` as the city gets every customer.

Good:

```csharp
using Microsoft.EntityFrameworkCore;

/// <summary>Looks up customers in the database of the shop.</summary>
/// <param name="shop">The connection to the database of the shop.</param>
public class DatabaseCustomerDirectory(ShopContext shop) : ICustomerDirectory
{
    /// <summary>Finds the customers to invite to an event in their city.</summary>
    /// <param name="city">The city as the user typed it in the search field.</param>
    public async Task<List<Customer>> FindByCityAsync(string city)
    {
        return await shop.Customers
            .Where(bool (Customer customer) => customer.City == city)
            .ToListAsync();
    }
}
```

Bad:

```csharp
using Microsoft.EntityFrameworkCore;

/// <summary>Looks up customers in the database of the shop.</summary>
/// <param name="shop">The connection to the database of the shop.</param>
public class DatabaseCustomerDirectory(ShopContext shop) : ICustomerDirectory
{
    /// <summary>Finds the customers to invite to an event in their city.</summary>
    /// <param name="city">The city as the user typed it in the search field.</param>
    public async Task<List<Customer>> FindByCityAsync(string city)
    {
        return await shop.Customers
            .FromSqlRaw("SELECT * FROM Customers WHERE City = '" + city + "'")
            .ToListAsync();
    }
}
```

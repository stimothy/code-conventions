# Queries

How code queries a database, in any language.

## Focus on structured data access

Focus on querying a database through an ORM, an entity framework or another structured data access layer, rather than writing raw queries.

- **ORM (object-relational mapper):** a library that maps database tables to classes and rows to objects, and writes the SQL for you, such as Hibernate for Java.
- **Entity framework:** an ORM built around entities, the classes that describe the data your software stores, such as Entity Framework for .NET.
- **Other structured data access layer:** a library that gives queries a fixed structure without mapping tables to classes, such as PDO for PHP. PDO still takes SQL text, so it counts as structured when it is used with prepared statements and bound values: the SQL holds placeholders, and the values are passed separately.
- **Raw query:** SQL text that the code puts together itself, such as by joining strings and values.

A structured layer handles the values in every query in the same way, so that each query does not have to get it right by itself. In a raw query, a value becomes part of the SQL text. When it comes from user input, that input can change what the query does, which is called SQL injection. Even a harmless value, such as a name with an apostrophe, can break the query.

A database is outside your own code, so the structured layer belongs in the adapter behind a [port](../general/architecture.md#focus-on-plug-and-play-ports). If the layer returns rows as associative arrays, the adapter turns them into [typed objects](../general/data-objects.md#use-typed-objects-not-associative-arrays).

The examples are in C# with Entity Framework Core, and `ShopContext` is the project's `DbContext`. In the good version, Entity Framework writes the SQL and passes `city` as a parameter. In the bad version, `city` becomes part of the SQL text, so a user who types `' OR '1'='1` as the city gets every customer.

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
            .Where(customer => customer.City == city)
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

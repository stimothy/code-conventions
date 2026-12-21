# File layout

The order of what is inside a source file.

## Order imports alphabetically

Order the imports of a file alphabetically.

In an alphabetical list, a reader can find an import or see that it is missing at a glance, and nobody has to decide where a new one goes.

Good, in TypeScript:

```typescript
import { Customer } from "./customer";
import { Invoice } from "./invoice";
import { Payment } from "./payment";
```

Bad:

```typescript
import { Payment } from "./payment";
import { Customer } from "./customer";
import { Invoice } from "./invoice";
```

## Order the contents of a file

Order the contents of a file like this:

1. Constants
2. Class properties
3. Constructors
4. Public functions
5. Protected and private functions

Functions include methods. Imports stay above the constants, because many languages expect them first. A constant that belongs to a class goes at the top of that class, and the rest of the class follows in the same order.

When every file has the same order, a reader knows where to look for each part. What the code works with and what it offers to other code come first, and the details of how it works come last.

Good, in TypeScript:

```typescript
import { CartItem } from "./cart-item";

/** The order value, in cents, from which delivery is free. */
export const FREE_DELIVERY_MINIMUM = 5000;

/** The items a customer has chosen but not yet ordered. */
export class ShoppingCart {
  private items: CartItem[];

  /** Restores the cart from the items saved on the last visit. */
  constructor(savedItems: CartItem[]) {
    this.items = savedItems;
  }

  /** Tells whether the customer has chosen enough to pay no delivery costs. */
  hasFreeDelivery(): boolean {
    return this.totalPrice() >= FREE_DELIVERY_MINIMUM;
  }

  private totalPrice(): number {
    // ...
  }
}
```

Bad:

```typescript
import { CartItem } from "./cart-item";

/** The items a customer has chosen but not yet ordered. */
export class ShoppingCart {
  private totalPrice(): number {
    // ...
  }

  /** Tells whether the customer has chosen enough to pay no delivery costs. */
  hasFreeDelivery(): boolean {
    return this.totalPrice() >= FREE_DELIVERY_MINIMUM;
  }

  /** Restores the cart from the items saved on the last visit. */
  constructor(savedItems: CartItem[]) {
    this.items = savedItems;
  }

  private items: CartItem[];
}

/** The order value, in cents, from which delivery is free. */
export const FREE_DELIVERY_MINIMUM = 5000;
```

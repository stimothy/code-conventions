# Theming

How a web app gets its colors in React, Angular and similar frameworks.

## Take colors from a shared theme

Create a theme that defines the colors of the web app, and have the whole web app, its components included, take its colors from there.

Color schemes then match across the web app. When each part picks its own colors, they drift apart, and a change of color has to be made in every part.

The examples use CSS custom properties, because they work with any framework. They are one way to define a theme, not the required one.

Good:

```css
:root {
  --color-action: #0b5cad;
  --color-action-text: #ffffff;
}

.order-button {
  background-color: var(--color-action);
  color: var(--color-action-text);
}

.search-button {
  background-color: var(--color-action);
  color: var(--color-action-text);
}
```

Bad:

```css
.order-button {
  background-color: #0b5cad;
  color: #ffffff;
}

.search-button {
  background-color: #1263b8;
  color: #fefefe;
}
```

## Support color blindness

Support these three types of color blindness when building a web app:

- **Protan:** red and green are hard to tell apart, because the cones for red are missing or work differently.
- **Deutan:** red and green are hard to tell apart, because the cones for green are missing or work differently.
- **Tritan:** blue and yellow are hard to tell apart, because the cones for blue are missing or work differently.

Cones are the cells in the eye that sense color.

People with color blindness cannot easily tell apart some colors that look different to others. A web app that does not support them can be hard for them to use.

## Support a light and a dark theme

Support both a light and a dark theme when building a web app.

Some people find light text on a dark background easier to read, and others find dark text on a light one easier. It can also depend on how bright their surroundings are.

# Docblocks

Documentation comments on public and exported functions, in any language.

## Document public functions with a docblock

Add a docblock comment to every public or exported function, including public methods. Write it in the documentation format that is the convention of the language.

A docblock tells callers what a function does and how to use it without reading its code. Editors and documentation tools can show it when it follows the language's own format.

The table gives examples of these formats. For any other language, use that language's own standard.

| Language | Documentation format |
| --- | --- |
| Go | [Go doc comments](https://go.dev/doc/comment) |
| Java | [Javadoc](https://docs.oracle.com/en/java/javase/25/docs/specs/javadoc/doc-comment-spec.html) |
| JavaScript | [JSDoc](https://jsdoc.app/) |
| PHP | [PHPDoc](https://docs.phpdoc.org/) |
| Python | [Docstrings (PEP 257)](https://peps.python.org/pep-0257/) |
| Rust | [rustdoc](https://doc.rust-lang.org/rustdoc/how-to-write-documentation.html) |
| TypeScript | [TSDoc](https://tsdoc.org/) |

Good, in TypeScript:

```typescript
/**
 * Converts a temperature from Celsius to Fahrenheit.
 *
 * @param celsius - The temperature in degrees Celsius.
 * @returns The temperature in degrees Fahrenheit.
 */
export function toFahrenheit(celsius: number): number {
  return celsius * 1.8 + 32;
}
```

Good, in Python, where the docblock is a string inside the function and PEP 257 defines no `@param` or `@returns` tags:

```python
def to_fahrenheit(celsius: float) -> float:
    """Convert a temperature from degrees Celsius to degrees Fahrenheit."""
    return celsius * 1.8 + 32
```

Bad, in TypeScript:

```typescript
export function toFahrenheit(celsius: number): number {
  return celsius * 1.8 + 32;
}
```

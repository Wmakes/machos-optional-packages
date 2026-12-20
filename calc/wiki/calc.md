# calc - Integer calculator

`calc` evaluates integer expressions. Pass an expression as arguments, or run it without arguments to enter one expression per line. An empty line or Ctrl+D ends interactive input.

## Examples

```sh
calc '2 + 3 * 4'
calc '0x80 >> 2'
calc '2 ** 10'
calc
```

## Expressions

Numbers are signed 64-bit integers. Decimal, `0x` hexadecimal, and `0b` binary literals are accepted. Operators include `+`, `-`, `*`, `/`, `%`, `**`, `&`, `|`, `^`, `~`, `<<`, and `>>`; parentheses group expressions. Results are printed in decimal, with hexadecimal for larger values.

An invalid expression reports an error. When given an expression as arguments, `calc` exits with status 1 on an error.

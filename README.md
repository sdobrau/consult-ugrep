# consult-ugrep

A `consult-ripgrep`-style search command for Emacs backed by
[ugrep](https://github.com/Genivia/ugrep).

It uses ugrep's grep-compatible output format so that Consult can parse and
preview the results.

## Requirements

- Emacs 29.1 or newer (required by Consult 3.x)
- [Consult](https://github.com/minad/consult)
- `ugrep`

## Usage

Load `consult-ugrep.el` and run:

```text
M-x consult-ugrep
```

The ugrep command line is configurable through `consult-ugrep-args`.

## Tests

```sh
emacs -Q --batch -L /path/to/consult -L . \
  -l consult-ugrep-test.el -f ert-run-tests-batch-and-exit
```

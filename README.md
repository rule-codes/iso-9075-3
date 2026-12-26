# iso-9075-3

Use this package when you need the call-level interface of ISO 9075-3: a connection, its rows, a reader, a database and their diagnostics.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/iso-9075-3", branch: "main")`
- `.product(name: "ISO 9075-3", package: "iso-9075-3")`, which needs `traits: ["Interface"]` on the `.package` line

## Products

- `ISO 9075-3` (library)

## Traits

- `Interface`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### ISO_9075_3

- `ISO.9075.3` (enum)
- `ISO.9075.3.Connection` (protocol)
- `ISO.9075.3.Database` (protocol)
- `ISO.9075.3.Diagnostic` (struct)
- `ISO.9075.3.Diagnostic.State` (struct)
- `ISO.9075.3.Error` (enum)
- `ISO.9075.3.Failure` (enum)
- `ISO.9075.3.Iteration` (enum)
- `ISO.9075.3.Reader` (protocol)
- `ISO.9075.3.Row` (protocol)
- `ISO.9075.3.Transaction` (enum)

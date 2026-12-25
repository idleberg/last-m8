# Coding Standards

swift-format (`.swift-format`) and SwiftLint (`.swiftlint.yml`) enforce formatting and lint rules; hk runs both before every commit. This file covers what they can't.

## Blank lines

Code is written in **paragraphs**: a few lines that do one thing. A blank line ends a paragraph, so the reader can see where one step of the logic stops and the next begins.

- **Blocks** (`if`, `guard`, `for`, `switch`, `do`, a closure body) get a blank line before and after, unless they open or close their enclosing block.
- **`return`** gets a blank line before it, unless it's the only statement in its block.
- **A comment** above a line or block gets a blank line before it, and none between it and the code it describes.

```swift
let data = try await post(parameters)

guard error == nil else {
	throw LastFMError(code: code, message: message)
}

return data
```

## Swift

- Swift 6 language mode, strict concurrency. UI state lives on the main actor; pure logic (`PlayTracker`, `LastFM.signature`) stays free of actors so tests can call it directly.
- Use the words from `GLOSSARY.md` in type, property and UI names.
- Failures go to the status line (`AppModel.report`), never to alerts or notifications. The exception is Launch at login, whose failure shows under its switch in Settings.

## Markdown

Markdown should read as well in raw text as it does rendered. Tables are aligned: pad each cell to its column's widest cell, so every `|` lines up.

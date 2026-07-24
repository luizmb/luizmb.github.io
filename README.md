# ios.lu

Static website and companion videocast about functional programming. Pure HTML and CSS — the
generated site ships zero JavaScript.

Articles are authored as typed Swift data (one file per article under
`Sources/Generator/Articles/`) and rendered to static HTML by a Swift generator:

- Swift syntax highlighting is done at build time with [swift-syntax](https://github.com/swiftlang/swift-syntax) —
  the browser receives pre-classified spans, no client-side highlighter
- Equations are native MathML, rendered by the browser engine
- Light/dark theme is pure CSS (`prefers-color-scheme`)
- Article cross-references (`[[slug]]`) are resolved and validated by the generator; links to
  unpublished drafts degrade to plain text

## Development

```bash
swift test                     # generator test suite
swift run Generator            # build the site into dist/, drafts included
swift run Generator --publish  # publish build: drafts excluded entirely
```

Serve `dist/` with any static file server, e.g.:

```bash
python3 -m http.server 4173 --directory dist
```

## Layout

- `Sources/GeneratorCore/` — content model, HTML/MathML rendering, highlighter, stylesheet, `World`
- `Sources/Generator/` — article content and the manifest (`main.swift`)
- `Tests/GeneratorCoreTests/` — generator tests
- `dist/` — generated output (not committed)

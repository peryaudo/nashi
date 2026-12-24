# swift-cmark

The CommonMark parser with GitHub's extensions that Apple keeps for Swift, at the commit of
`toolchain/PINS.json` named in `VERSION`: the C sources and headers of `src/` and `extensions/`,
with the license file `COPYING`. The parts `COPYING` lists for the specification text and the test
programs are not here.

Files changed: none.

Files added: `README.md`, `VERSION`.

`Sources/ObjCRuntime/build-frameworks` compiles these with Nashi's interface in
`Sources/ObjCRuntime/MarkdownBackend` into `libNashiMarkdown.so`, which SwiftUI links for the
Markdown of a text (ADR-0336, `docs/spec/SwiftUI/TextContents.md`).

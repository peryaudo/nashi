// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_markdown_interpreted_syntax_raw_values(_ r: Recorder) {
    let type = AttributedString.MarkdownParsingOptions.InterpretedSyntax.self
    let full = type.full.rawValue
    let inlineOnly = type.inlineOnly.rawValue
    let inlineOnlyPreservingWhitespace = type.inlineOnlyPreservingWhitespace.rawValue
    r.record("rawType", String(describing: Swift.type(of: full)))
    r.record("full", full)
    r.record("inlineOnly", inlineOnly)
    r.record("inlineOnlyPreservingWhitespace", inlineOnlyPreservingWhitespace)
}

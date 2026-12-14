// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.InterpretedSyntax.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_InterpretedSyntax(
    _ r: Recorder
) {
    let type: Any.Type = AttributedString.MarkdownParsingOptions.InterpretedSyntax.self
    _ = type
    r.record("compiled", true)
}

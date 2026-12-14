// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.InterpretedSyntax.full.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_InterpretedSyntax_full(
    _ r: Recorder
) {
    let value: AttributedString.MarkdownParsingOptions.InterpretedSyntax = .full
    _ = value
    r.record("compiled", true)
}

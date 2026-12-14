// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.InterpretedSyntax.inlineOnly.
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_InterpretedSyntax_inlineOnly(
        _ r: Recorder
    )
{
    let value: AttributedString.MarkdownParsingOptions.InterpretedSyntax = .inlineOnly
    _ = value
    r.record("compiled", true)
}

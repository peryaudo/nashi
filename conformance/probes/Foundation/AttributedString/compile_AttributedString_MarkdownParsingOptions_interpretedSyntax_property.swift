// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.interpretedSyntax.
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_interpretedSyntax_property(
        _ r: Recorder
    )
{
    let signature:
        (AttributedString.MarkdownParsingOptions) -> AttributedString.MarkdownParsingOptions.InterpretedSyntax =
            { $0.interpretedSyntax }
    _ = signature
    let setter:
        (
            inout AttributedString.MarkdownParsingOptions,
            AttributedString.MarkdownParsingOptions.InterpretedSyntax
        ) -> Void = { $0.interpretedSyntax = $1 }
    _ = setter
    r.record("compiled", true)
}

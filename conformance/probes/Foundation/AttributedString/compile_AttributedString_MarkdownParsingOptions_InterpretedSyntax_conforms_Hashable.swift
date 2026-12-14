// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.InterpretedSyntax:Hashable.
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_InterpretedSyntax_conforms_Hashable(
        _ r: Recorder
    )
{
    func requireConformance<T: Hashable>(_ type: T.Type) {}
    requireConformance(AttributedString.MarkdownParsingOptions.InterpretedSyntax.self)
    r.record("compiled", true)
}

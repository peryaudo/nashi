// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.FailurePolicy:Equatable.
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_FailurePolicy_conforms_Equatable(
        _ r: Recorder
    )
{
    func requireConformance<T: Equatable>(_ type: T.Type) {}
    requireConformance(AttributedString.MarkdownParsingOptions.FailurePolicy.self)
    r.record("compiled", true)
}

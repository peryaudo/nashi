// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.FailurePolicy.returnPartiallyParsedIfPossible.
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_FailurePolicy_returnPartiallyParsedIfPossible(
        _ r: Recorder
    )
{
    let value: AttributedString.MarkdownParsingOptions.FailurePolicy = .returnPartiallyParsedIfPossible
    _ = value
    r.record("compiled", true)
}

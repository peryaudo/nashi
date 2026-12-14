// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.FailurePolicy.throwError.
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_FailurePolicy_throwError(
        _ r: Recorder
    )
{
    let value: AttributedString.MarkdownParsingOptions.FailurePolicy = .throwError
    _ = value
    r.record("compiled", true)
}

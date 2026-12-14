// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.failurePolicy.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_failurePolicy_property(
    _ r: Recorder
) {
    let signature:
        (AttributedString.MarkdownParsingOptions) -> AttributedString.MarkdownParsingOptions.FailurePolicy = {
            $0.failurePolicy
        }
    _ = signature
    let setter:
        (inout AttributedString.MarkdownParsingOptions, AttributedString.MarkdownParsingOptions.FailurePolicy)
            -> Void = { $0.failurePolicy = $1 }
    _ = setter
    r.record("compiled", true)
}

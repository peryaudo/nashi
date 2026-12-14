// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.FailurePolicy.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_FailurePolicy(
    _ r: Recorder
) {
    let type: Any.Type = AttributedString.MarkdownParsingOptions.FailurePolicy.self
    _ = type
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_markdown_failure_policy_raw_values(_ r: Recorder) {
    let type = AttributedString.MarkdownParsingOptions.FailurePolicy.self
    let throwError = type.throwError.rawValue
    let returnPartiallyParsedIfPossible = type.returnPartiallyParsedIfPossible.rawValue
    r.record("rawType", String(describing: Swift.type(of: throwError)))
    r.record("throwError", throwError)
    r.record("returnPartiallyParsedIfPossible", returnPartiallyParsedIfPossible)
}

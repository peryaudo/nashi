// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedStringFormattingContextKey: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSAttributedStringFormattingContextKey(_ r: Recorder) {
    let type: Any.Type = NSAttributedStringFormattingContextKey.self
    _ = type
    r.record("compiled", true)
}

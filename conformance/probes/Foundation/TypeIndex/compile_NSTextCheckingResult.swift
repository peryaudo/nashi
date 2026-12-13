// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSTextCheckingResult(_ r: Recorder) {
    let type: AnyObject.Type = NSTextCheckingResult.self
    _ = type
    r.record("compiled", true)
}

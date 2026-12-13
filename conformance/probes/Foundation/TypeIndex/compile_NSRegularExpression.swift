// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSRegularExpression(_ r: Recorder) {
    let type: AnyObject.Type = NSRegularExpression.self
    _ = type
    r.record("compiled", true)
}

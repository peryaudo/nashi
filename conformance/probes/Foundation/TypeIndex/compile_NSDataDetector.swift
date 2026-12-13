// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDataDetector: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSDataDetector(_ r: Recorder) {
    let type: AnyObject.Type = NSDataDetector.self
    _ = type
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_class_NSCoder(_ r: Recorder) {
    let type: NSObject.Type = NSCoder.self
    _ = type
    r.record("compiled", true)
}

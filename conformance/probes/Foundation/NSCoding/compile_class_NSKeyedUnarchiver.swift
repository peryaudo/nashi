// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_class_NSKeyedUnarchiver(_ r: Recorder) {
    let type: NSCoder.Type = NSKeyedUnarchiver.self
    _ = type
    r.record("compiled", true)
}

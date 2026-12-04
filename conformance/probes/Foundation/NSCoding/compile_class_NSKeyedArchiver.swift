// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_class_NSKeyedArchiver(_ r: Recorder) {
    let type: NSCoder.Type = NSKeyedArchiver.self
    _ = type
    r.record("compiled", true)
}

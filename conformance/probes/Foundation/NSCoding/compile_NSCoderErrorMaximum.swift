// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoderErrorMaximum: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoderErrorMaximum(_ r: Recorder) {
    let value: Int = NSCoderErrorMaximum
    _ = value
    r.record("compiled", true)
}

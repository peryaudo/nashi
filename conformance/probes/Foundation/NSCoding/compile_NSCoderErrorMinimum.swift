// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoderErrorMinimum: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoderErrorMinimum(_ r: Recorder) {
    let value: Int = NSCoderErrorMinimum
    _ = value
    r.record("compiled", true)
}

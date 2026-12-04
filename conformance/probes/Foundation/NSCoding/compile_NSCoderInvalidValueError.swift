// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoderInvalidValueError: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoderInvalidValueError(_ r: Recorder) {
    let value: Int = NSCoderInvalidValueError
    _ = value
    r.record("compiled", true)
}

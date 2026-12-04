// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoderReadCorruptError: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoderReadCorruptError(_ r: Recorder) {
    let value: Int = NSCoderReadCorruptError
    _ = value
    r.record("compiled", true)
}

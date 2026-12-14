// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueValidationError: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueValidationError(_ r: Recorder) {
    let f: Int = NSKeyValueValidationError
    _ = f
    r.record("compiled", true)
}

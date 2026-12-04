// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoderValueNotFoundError: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoderValueNotFoundError(_ r: Recorder) {
    let value: Int = NSCoderValueNotFoundError
    _ = value
    r.record("compiled", true)
}

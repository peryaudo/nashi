// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.error: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_error(_ r: Recorder) {
    let path: KeyPath<NSCoder, (any Error)?> = \NSCoder.error
    _ = path
    r.record("compiled", true)
}

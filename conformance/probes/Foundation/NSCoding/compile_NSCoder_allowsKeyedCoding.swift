// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.allowsKeyedCoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_allowsKeyedCoding(_ r: Recorder) {
    let path: KeyPath<NSCoder, Bool> = \NSCoder.allowsKeyedCoding
    _ = path
    r.record("compiled", true)
}

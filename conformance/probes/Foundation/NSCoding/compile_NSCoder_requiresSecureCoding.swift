// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.requiresSecureCoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_requiresSecureCoding(_ r: Recorder) {
    let path: KeyPath<NSCoder, Bool> = \NSCoder.requiresSecureCoding
    _ = path
    r.record("compiled", true)
}

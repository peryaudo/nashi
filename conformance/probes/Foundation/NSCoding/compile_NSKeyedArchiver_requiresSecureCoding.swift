// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.requiresSecureCoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_requiresSecureCoding(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NSKeyedArchiver, Bool> = \NSKeyedArchiver.requiresSecureCoding
    _ = path
    r.record("compiled", true)
}

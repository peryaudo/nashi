// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.requiresSecureCoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_requiresSecureCoding(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NSKeyedUnarchiver, Bool> = \NSKeyedUnarchiver.requiresSecureCoding
    _ = path
    r.record("compiled", true)
}

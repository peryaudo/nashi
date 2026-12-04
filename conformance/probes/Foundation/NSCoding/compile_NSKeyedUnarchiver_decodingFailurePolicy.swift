// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodingFailurePolicy: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodingFailurePolicy(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NSKeyedUnarchiver, NSCoder.DecodingFailurePolicy> = \NSKeyedUnarchiver.decodingFailurePolicy
    _ = path
    r.record("compiled", true)
}

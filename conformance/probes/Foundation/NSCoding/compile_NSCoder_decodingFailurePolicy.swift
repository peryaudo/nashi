// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodingFailurePolicy: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodingFailurePolicy(_ r: Recorder) {
    let path: KeyPath<NSCoder, NSCoder.DecodingFailurePolicy> = \NSCoder.decodingFailurePolicy
    _ = path
    r.record("compiled", true)
}

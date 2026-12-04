// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.DecodingFailurePolicy.rawValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_DecodingFailurePolicy_rawValue(_ r: Recorder) {
    let path: KeyPath<NSCoder.DecodingFailurePolicy, Int> = \NSCoder.DecodingFailurePolicy.rawValue
    _ = path
    r.record("compiled", true)
}

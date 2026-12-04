// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.DecodingFailurePolicy: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_type_NSCoder_DecodingFailurePolicy(_ r: Recorder) {
    let type: NSCoder.DecodingFailurePolicy.Type = NSCoder.DecodingFailurePolicy.self
    _ = type
    r.record("compiled", true)
}

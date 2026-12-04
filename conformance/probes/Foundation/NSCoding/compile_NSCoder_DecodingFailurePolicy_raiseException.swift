// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.DecodingFailurePolicy.raiseException: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_DecodingFailurePolicy_raiseException(_ r: Recorder) {
    let value: NSCoder.DecodingFailurePolicy = NSCoder.DecodingFailurePolicy.raiseException
    _ = value
    r.record("compiled", true)
}

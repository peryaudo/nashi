// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.DecodingFailurePolicy.setErrorAndReturn: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_DecodingFailurePolicy_setErrorAndReturn(_ r: Recorder) {
    let value: NSCoder.DecodingFailurePolicy = NSCoder.DecodingFailurePolicy.setErrorAndReturn
    _ = value
    r.record("compiled", true)
}

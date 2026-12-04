// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.DecodingFailurePolicy.setErrorAndReturn, in another form than the public probe compile_NSCoder_DecodingFailurePolicy_setErrorAndReturn.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_DecodingFailurePolicy_setErrorAndReturn_other(_ r: Recorder) {
    let value: NSCoder.DecodingFailurePolicy = .setErrorAndReturn
    _ = value
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.DecodingFailurePolicy.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_DecodingFailurePolicy_init_rawValue(_ r: Recorder) {
    let f: (Int) -> NSCoder.DecodingFailurePolicy? = NSCoder.DecodingFailurePolicy.init(rawValue:)
    _ = f
    r.record("compiled", true)
}

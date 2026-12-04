// SPDX-License-Identifier: Apache-2.0
// K4: rawValue of NSCoder.DecodingFailurePolicy.raiseException is accepted as Int.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_k4_rawvalue_int(_ r: Recorder) {
    let value: Int = NSCoder.DecodingFailurePolicy.raiseException.rawValue
    r.record("raw_value", value)
}

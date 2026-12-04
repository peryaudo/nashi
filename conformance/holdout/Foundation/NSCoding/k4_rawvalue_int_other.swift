// SPDX-License-Identifier: Apache-2.0
// K4: as the public probe k4_rawvalue_int, with setErrorAndReturn.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_k4_rawvalue_int_other(_ r: Recorder) {
    let value: Int = NSCoder.DecodingFailurePolicy.setErrorAndReturn.rawValue
    r.record("raw_value", value)
}

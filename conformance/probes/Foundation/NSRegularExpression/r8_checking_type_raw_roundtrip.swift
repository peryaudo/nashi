// SPDX-License-Identifier: Apache-2.0
// init(rawValue:) keeps every bit.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r8_checking_type_raw_roundtrip(_ r: Recorder) {
    let v = NSTextCheckingResult.CheckingType(rawValue: 0x8000_0005)
    r.record("raw", v.rawValue)
    r.record("max", NSTextCheckingResult.CheckingType(rawValue: UInt64.max).rawValue == UInt64.max)
}

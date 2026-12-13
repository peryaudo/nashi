// SPDX-License-Identifier: Apache-2.0
// init(rawValue:) keeps every bit.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r8_options_raw_roundtrip(_ r: Recorder) {
    let v = NSRegularExpression.Options(rawValue: 0x8000_0005)
    r.record("raw", v.rawValue)
    r.record("max", NSRegularExpression.Options(rawValue: UInt.max).rawValue == UInt.max)
}

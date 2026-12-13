// SPDX-License-Identifier: Apache-2.0
// Y13: raw values of two exception names.
// Holdout twin: other inputs.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y13_exception_names_other(_ r: Recorder) {
    r.record("invalid_argument_matches", NSExceptionName.invalidArgumentException == NSExceptionName(rawValue: "NSInvalidArgumentException"))
    r.record("range_matches", NSExceptionName.rangeException == NSExceptionName(rawValue: "NSRangeException"))
    r.record("lengths", [NSExceptionName.invalidArgumentException.rawValue.count, NSExceptionName.rangeException.rawValue.count])
}

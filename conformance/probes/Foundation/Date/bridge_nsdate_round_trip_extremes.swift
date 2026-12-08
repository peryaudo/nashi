// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_bridge_nsdate_round_trip_extremes(_ r: Recorder) {
    let negativeZero = (Date(timeIntervalSinceReferenceDate: -0.0) as NSDate) as Date
    r.record("negativeZeroSignIsMinus", negativeZero.timeIntervalSinceReferenceDate.sign == .minus)
    let infinity = (Date(timeIntervalSinceReferenceDate: .infinity) as NSDate) as Date
    r.record("infinity", infinity.timeIntervalSinceReferenceDate)
    let largest = (Date(timeIntervalSinceReferenceDate: .greatestFiniteMagnitude) as NSDate) as Date
    r.record("largestKept", largest.timeIntervalSinceReferenceDate == .greatestFiniteMagnitude)
    let smallest = (Date(timeIntervalSinceReferenceDate: .leastNonzeroMagnitude) as NSDate) as Date
    r.record("leastNonzeroKept", smallest.timeIntervalSinceReferenceDate == .leastNonzeroMagnitude)
    r.record("distantPast", ((Date.distantPast as NSDate) as Date) == Date.distantPast)
}

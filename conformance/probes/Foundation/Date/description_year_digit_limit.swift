// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_year_digit_limit(_ r: Recorder) {
    // The first seconds of the years 100000 and 1000000 (Gregorian) and -10000, -100000 and
    // -1000000 (Julian, astronomical numbering).
    let instants: [Double] = [
        3092549673600, 31493806473600,
        -378721699200, -3218905699200, -31620745699200,
    ]
    var at: [String] = []
    var before: [String] = []
    for instant in instants {
        at.append(Date(timeIntervalSinceReferenceDate: instant).description)
        before.append(Date(timeIntervalSinceReferenceDate: instant - 1).description)
    }
    r.record("atYearStart", at)
    r.record("secondBefore", before)
}

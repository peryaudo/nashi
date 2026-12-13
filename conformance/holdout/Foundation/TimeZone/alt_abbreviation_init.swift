// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_abbreviation_init(_ r: Recorder) {
    for input in ["CET", "IST", "BST", "HKT", "Gmt", "XYZ", "GMT-03:00"] {
        r.record(input, TimeZone(abbreviation: input)?.identifier)
        r.record("class.\(input)", NSTimeZone(abbreviation: input)?.name)
    }
}

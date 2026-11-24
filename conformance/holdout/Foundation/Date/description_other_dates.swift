// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_other_dates(_ r: Recorder) {
    r.record("year2020", Date(timeIntervalSinceReferenceDate: 613917296).description)
    r.record("year2038", Date(timeIntervalSince1970: 2147483648).description)
    r.record("year1900", Date(timeIntervalSinceReferenceDate: -3187296000).description)
    r.record("fraction", Date(timeIntervalSinceReferenceDate: 632395800.75).description)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_equal_adjacent_doubles(_ r: Recorder) {
    let value = 700000000.0
    r.record("nextUpEqual", Date(timeIntervalSinceReferenceDate: value) == Date(timeIntervalSinceReferenceDate: value.nextUp))
    r.record("nextDownEqual", Date(timeIntervalSinceReferenceDate: value) == Date(timeIntervalSinceReferenceDate: value.nextDown))
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_1970_fraction_other(_ r: Recorder) {
    let date = Date(timeIntervalSince1970: 1234567890.123)
    r.record("since1970IsExact", date.timeIntervalSince1970 == 1234567890.123)
    r.record("sinceReferenceIsDifference", date.timeIntervalSinceReferenceDate == 1234567890.123 - 978307200.0)
    r.record("equalsReferenceForm", date == Date(timeIntervalSinceReferenceDate: 1234567890.123 - 978307200.0))
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_1970_fraction_round_trip(_ r: Recorder) {
    let date = Date(timeIntervalSince1970: 0.1)
    r.record("since1970IsExact", date.timeIntervalSince1970 == 0.1)
    r.record("sinceReferenceIsDifference", date.timeIntervalSinceReferenceDate == 0.1 - 978307200.0)
    r.record("errorNanoseconds", ((date.timeIntervalSince1970 - 0.1) * 1e9).rounded())
}

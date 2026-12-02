// SPDX-License-Identifier: Apache-2.0
// F3: whether fireDate of a new timer equals the constant date it was made with, for a whole number
// of seconds and for a fraction; when not equal, whether the difference is under a millisecond.
import Foundation
import ProbeKit

private func check(_ r: Recorder, _ key: String, _ date: Date) {
    let timer = Timer(fire: date, interval: 0, repeats: false) { _ in }
    r.record(key + "_equal", timer.fireDate == date)
    r.record(key + "_within_1ms", abs(timer.fireDate.timeIntervalSince(date)) < 0.001)
    timer.invalidate()
}

func probe_Foundation_RunLoop_f3_fire_date_exact(_ r: Recorder) {
    check(r, "whole", Date(timeIntervalSinceReferenceDate: 4_000_000_000))
    check(r, "fraction", Date(timeIntervalSinceReferenceDate: 4_000_000_000.123456789))
}

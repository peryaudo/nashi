// SPDX-License-Identifier: Apache-2.0
// F3: whether fireDate of a new timer equals the date it was made with, for the distant future, the
// distant past, and a past constant; when not equal, whether the difference is under a millisecond.
import Foundation
import ProbeKit

private func check(_ r: Recorder, _ key: String, _ date: Date) {
    let timer = Timer(fire: date, interval: 0, repeats: false) { _ in }
    r.record(key + "_equal", timer.fireDate == date)
    r.record(key + "_within_1ms", abs(timer.fireDate.timeIntervalSince(date)) < 0.001)
    timer.invalidate()
}

func probe_Foundation_RunLoop_f3_fire_date_distant(_ r: Recorder) {
    check(r, "distant_future", Date.distantFuture)
    check(r, "distant_past", Date.distantPast)
    check(r, "past_constant", Date(timeIntervalSinceReferenceDate: 1000))
}

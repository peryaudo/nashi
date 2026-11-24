// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distant_future_adding(_ r: Recorder) {
    r.record("nextSecond", Date.distantFuture.addingTimeInterval(1).timeIntervalSinceReferenceDate)
    r.record("stillAfterPast", Date.distantFuture.addingTimeInterval(1) > Date.distantPast)
    r.record("days", Date.distantFuture.timeIntervalSinceReferenceDate / 86400)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distant_stable(_ r: Recorder) {
    r.record("futureEqual", Date.distantFuture == Date.distantFuture)
    r.record("pastEqual", Date.distantPast == Date.distantPast)
    r.record("futureFinite", Date.distantFuture.timeIntervalSinceReferenceDate.isFinite)
    r.record("pastFinite", Date.distantPast.timeIntervalSinceReferenceDate.isFinite)
}

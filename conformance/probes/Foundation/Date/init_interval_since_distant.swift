// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_interval_since_distant(_ r: Recorder) {
    r.record("afterFuture", Date(timeInterval: 1, since: Date.distantFuture).timeIntervalSinceReferenceDate)
    r.record("beforePast", Date(timeInterval: -1, since: Date.distantPast).timeIntervalSinceReferenceDate)
}

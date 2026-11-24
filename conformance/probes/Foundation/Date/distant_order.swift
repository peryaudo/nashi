// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distant_order(_ r: Recorder) {
    r.record("pastBeforeFuture", Date.distantPast < Date.distantFuture)
    r.record("compare", Date.distantPast.compare(Date.distantFuture).rawValue)
    r.record("pastBeforeReference", Date.distantPast < Date(timeIntervalSinceReferenceDate: 0))
    r.record("futureAfterReference", Date.distantFuture > Date(timeIntervalSinceReferenceDate: 0))
}

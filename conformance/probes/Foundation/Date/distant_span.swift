// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distant_span(_ r: Recorder) {
    r.record("span", Date.distantFuture.timeIntervalSince(Date.distantPast))
    r.record("days", Date.distantFuture.timeIntervalSince(Date.distantPast) / 86400)
}

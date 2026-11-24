// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distant_past_since_1970(_ r: Recorder) {
    r.record("since1970", Date.distantPast.timeIntervalSince1970)
    r.record("days", Date.distantPast.timeIntervalSinceReferenceDate / 86400)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_interval_since_basic(_ r: Recorder) {
    let base = Date(timeIntervalSinceReferenceDate: 100)
    r.record("sinceReference", Date(timeInterval: 60, since: base).timeIntervalSinceReferenceDate)
}

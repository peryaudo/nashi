// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_minus_basic(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 100)
    r.record("sinceReference", (date - 60).timeIntervalSinceReferenceDate)
}

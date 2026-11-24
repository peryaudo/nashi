// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distant_past_value(_ r: Recorder) {
    r.record("sinceReference", Date.distantPast.timeIntervalSinceReferenceDate)
}

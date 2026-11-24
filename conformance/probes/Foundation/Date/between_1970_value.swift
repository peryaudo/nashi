// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_between_1970_value(_ r: Recorder) {
    r.record("seconds", Date.timeIntervalBetween1970AndReferenceDate)
}

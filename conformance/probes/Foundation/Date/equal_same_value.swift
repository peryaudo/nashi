// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_equal_same_value(_ r: Recorder) {
    r.record("equal", Date(timeIntervalSinceReferenceDate: 12.5) == Date(timeIntervalSinceReferenceDate: 12.5))
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_valid_without_calendar(_ r: Recorder) {
    let n = NSDateComponents()
    n.year = 2024; n.month = 3; n.day = 9
    r.record("isValidDate", n.isValidDate)
}

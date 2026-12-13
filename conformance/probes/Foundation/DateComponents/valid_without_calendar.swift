// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_without_calendar(_ r: Recorder) {
    let c = DateComponents(year: 2024, month: 3, day: 9)
    r.record("isValidDate", c.isValidDate)
}

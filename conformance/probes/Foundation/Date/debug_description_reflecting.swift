// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_debug_description_reflecting(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 613917296)
    r.record("reflecting", String(reflecting: date))
    r.record("sameAsDebugDescription", String(reflecting: date) == date.debugDescription)
}

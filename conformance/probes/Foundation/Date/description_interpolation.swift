// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_interpolation(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 613917296)
    r.record("interpolated", "\(date)")
    r.record("sameAsDescription", "\(date)" == date.description)
    r.record("sameAsDescribing", String(describing: date) == date.description)
}

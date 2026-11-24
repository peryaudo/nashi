// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_mirror_display_style(_ r: Recorder) {
    let mirror = Mirror(reflecting: Date(timeIntervalSinceReferenceDate: 12.5))
    r.record("isStruct", mirror.displayStyle == .struct)
    r.record("hasStyle", mirror.displayStyle != nil)
    r.record("subjectIsDate", mirror.subjectType == Date.self)
}

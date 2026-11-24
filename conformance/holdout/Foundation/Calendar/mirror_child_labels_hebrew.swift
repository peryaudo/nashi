// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_mirror_child_labels_hebrew(_ r: Recorder) {
    var cal = Calendar(identifier: .hebrew)
    cal.timeZone = TimeZone(identifier: "Asia/Jerusalem")!
    cal.locale = Locale(identifier: "he_IL")
    let mirror = Mirror(reflecting: cal)
    r.record("labels", mirror.children.map { $0.label ?? "<nil>" })
    r.record("count", mirror.children.count)
}

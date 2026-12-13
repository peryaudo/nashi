// SPDX-License-Identifier: Apache-2.0
// U23.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_mirror_named_zone(_ r: Recorder) {
    let zone = TimeZone(identifier: "Asia/Tokyo")!
    let mirror = Mirror(reflecting: zone)
    r.record("style", mirror.displayStyle.map { String(describing: $0) })
    r.record("count", mirror.children.count)
    r.record("labels", mirror.children.map { $0.label ?? "none" })
    for child in mirror.children where child.label != "tz" {
        r.record("value.\(child.label ?? "none")", String(describing: child.value))
    }
    r.record("customCount", zone.customMirror.children.count)
}

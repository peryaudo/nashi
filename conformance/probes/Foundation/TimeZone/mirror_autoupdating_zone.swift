// SPDX-License-Identifier: Apache-2.0
// U23: the autoupdating zone.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_mirror_autoupdating_zone(_ r: Recorder) {
    let zone = TimeZone.autoupdatingCurrent
    let mirror = zone.customMirror
    r.record("style", mirror.displayStyle.map { String(describing: $0) })
    r.record("labels", mirror.children.map { $0.label ?? "none" })
    r.record("identifier", mirror.children.first { $0.label == "identifier" }.map { String(describing: $0.value) })
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_unitsStyle_set_get_each(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.unitsStyle = .positional
    r.record("positional", f.unitsStyle == .positional)
    f.unitsStyle = .abbreviated
    r.record("abbreviated", f.unitsStyle == .abbreviated)
    f.unitsStyle = .short
    r.record("short", f.unitsStyle == .short)
    f.unitsStyle = .full
    r.record("full", f.unitsStyle == .full)
    f.unitsStyle = .spellOut
    r.record("spellOut", f.unitsStyle == .spellOut)
    f.unitsStyle = .brief
    r.record("brief", f.unitsStyle == .brief)
}

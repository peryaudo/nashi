// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_localizedString_minute_second(_ r: Recorder) {
    let components = DateComponents(minute: 90, second: 5)
    for (name, style) in [("positional", DateComponentsFormatter.UnitsStyle.positional), ("abbreviated", .abbreviated), ("short", .short), ("full", .full), ("spellOut", .spellOut), ("brief", .brief)] {
        let text = DateComponentsFormatter.localizedString(from: components, unitsStyle: style)
        let f = DateComponentsFormatter()
        f.unitsStyle = style
        r.record(name + "_isNil", text == nil)
        r.record(name + "_matchesDefault", text == f.string(from: components))
        f.allowedUnits = [.year, .month, .weekOfMonth, .day, .hour, .minute, .second]
        r.record(name + "_matchesAllUnits", text == f.string(from: components))
        f.allowedUnits = [.hour, .minute, .second]
        r.record(name + "_matchesClockUnits", text == f.string(from: components))
    }
}

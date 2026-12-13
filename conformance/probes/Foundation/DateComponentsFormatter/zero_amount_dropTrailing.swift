// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zero_amount_dropTrailing(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.allowedUnits = [.hour, .minute, .second]
    f.zeroFormattingBehavior = .dropTrailing
    let styles: [(String, DateComponentsFormatter.UnitsStyle)] = [("positional", .positional), ("abbreviated", .abbreviated), ("short", .short), ("full", .full), ("spellOut", .spellOut), ("brief", .brief)]
    for (name, style) in styles {
        f.unitsStyle = style
        r.record(name + "_interval", f.string(from: TimeInterval(0)))
        r.record(name + "_components", f.string(from: DateComponents(second: 0)))
        r.record(name + "_empty", f.string(from: DateComponents()))
    }
}

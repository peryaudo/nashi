// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroBehavior_interval_one_hour(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour, .minute, .second]
    f.zeroFormattingBehavior = .`default`
    r.record("default", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = .dropLeading
    r.record("dropLeading", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = .dropMiddle
    r.record("dropMiddle", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = .dropTrailing
    r.record("dropTrailing", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = .dropAll
    r.record("dropAll", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = .pad
    r.record("pad", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = []
    r.record("none", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = [.dropLeading, .dropTrailing]
    r.record("leadingTrailing", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = [.dropLeading, .dropMiddle]
    r.record("leadingMiddle", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = [.dropMiddle, .dropTrailing]
    r.record("middleTrailing", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = [.pad, .dropLeading]
    r.record("padLeading", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = [.pad, .dropAll]
    r.record("padDropAll", f.string(from: TimeInterval(3600)))
    f.zeroFormattingBehavior = [.`default`, .pad]
    r.record("defaultPad", f.string(from: TimeInterval(3600)))
}

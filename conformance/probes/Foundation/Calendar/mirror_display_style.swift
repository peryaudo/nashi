// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_mirror_display_style(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let style = cal.customMirror.displayStyle
    var name = "other"
    if style == nil { name = "nil" }
    if style == .struct { name = "struct" }
    if style == .class { name = "class" }
    if style == .enum { name = "enum" }
    if style == .tuple { name = "tuple" }
    r.record("style", name)
}

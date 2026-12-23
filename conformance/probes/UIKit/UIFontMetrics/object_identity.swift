// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_object_identity(_ r: Recorder) {
    let a = UIFontMetrics.default
    let b = UIFontMetrics(forTextStyle: .body)
    let c = UIFont.TextStyle.body.metrics
    let pairs: [(String, UIFontMetrics, UIFontMetrics)] = [
        ("defaultDefault", a, UIFontMetrics.default),
        ("initInit", b, UIFontMetrics(forTextStyle: .body)),
        ("styleStyle", c, UIFont.TextStyle.body.metrics),
        ("defaultInit", a, b),
        ("defaultStyle", a, c),
        ("initStyle", b, c),
        ("bodyHeadline", b, UIFontMetrics(forTextStyle: .headline)),
    ]
    for (label, x, y) in pairs {
        r.record(label, [x === y, x == y, x.hashValue == y.hashValue])
    }
}

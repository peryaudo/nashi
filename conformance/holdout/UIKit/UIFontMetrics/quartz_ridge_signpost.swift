// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_quartz_ridge_signpost(_ r: Recorder) {
    let a = UIFontMetrics(forTextStyle: .caption1)
    let b = UIFont.TextStyle.caption1.metrics
    let c = UIFontMetrics(forTextStyle: .title1)
    for (label, x, y) in [("sameStyle", a, b), ("otherStyle", a, c), ("itself", c, c)] {
        r.record(label, [x === y, x == y, x.hashValue == y.hashValue])
    }
}

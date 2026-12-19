// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: tag_range
@MainActor
func probe_UIKit_UIView_winter_pine_road(_ r: Recorder) {
    let v = UIView()
    for (i,t) in [-21,Int.min,Int.max,0].enumerated() {
        v.tag = t
        r.record("tag"+String(i),v.tag)
    }
}

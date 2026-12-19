// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_tag_range(_ r: Recorder) {
    let v = UIView()
    for (i,t) in [-9,Int.min,Int.max,0].enumerated() {
        v.tag = t
        r.record("tag"+String(i),v.tag)
    }
}

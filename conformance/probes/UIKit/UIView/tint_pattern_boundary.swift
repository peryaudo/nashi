// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_tint_pattern_boundary(_ r: Recorder) {
    let v = UIView()
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 4,height: 4))
    let image = renderer.image { context in
        UIColor.red.setFill()
        context.fill(CGRect(x:0,y:0,width:4,height:4))
    }
    let child = UIView()
    v.addSubview(child)
    let pattern = UIColor(patternImage: image)
    v.tintColor = pattern
    r.record("assigned",v.tintColor != nil)
    r.record("equal", v.tintColor == pattern)
    r.record("childEqual", child.tintColor == pattern)
    r.record("inherited", child.tintColor == v.tintColor)
}

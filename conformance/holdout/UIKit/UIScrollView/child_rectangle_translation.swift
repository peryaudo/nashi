// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_child_rectangle_translation(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    parent.addSubview(v)
    let child = UIView(frame: CGRect(x: 50, y: 70, width: 25, height: 30))
    v.addSubview(child)
    v.contentOffset = CGPoint(x: 42, y: 17)
    r.record("childFrame", child.frame, as: .geometry)
    r.record("converted", child.convert(child.bounds, to: parent), as: .geometry)
}

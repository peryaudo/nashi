// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_protruding_descendant_selection(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let parent = UIView(frame: CGRect(x: 20, y: 20, width: 60, height: 60))
    let child = UIView(frame: CGRect(x: 30, y: 30, width: 60, height: 60))
    root.addSubview(parent)
    parent.addSubview(child)
    r.record("nested", root.hitTest(CGPoint(x: 55, y: 55), with: nil) === child)
    let outside = CGPoint(x: 85, y: 85)
    r.record("unclipped", root.hitTest(outside, with: nil) === root)
    parent.clipsToBounds = true
    r.record("clipped", root.hitTest(outside, with: nil) === root)
    r.record("outsideRoot", root.hitTest(CGPoint(x: 201, y: 100), with: nil) == nil)
}

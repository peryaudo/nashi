// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_obscured_rectangle_eligibility(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let child = UIView(frame: root.bounds)
    root.addSubview(child)
    let p = CGPoint(x: 75, y: 75)
    r.record("defaultEnabled", child.isUserInteractionEnabled)
    child.isHidden = true
    r.record("hidden", root.hitTest(p, with: nil) === root)
    r.record("hiddenDirect", child.hitTest(p, with: nil) == nil)
    child.isHidden = false
    child.isUserInteractionEnabled = false
    r.record("disabled", root.hitTest(p, with: nil) === root)
    r.record("disabledDirect", child.hitTest(p, with: nil) == nil)
    child.isUserInteractionEnabled = true
    root.isUserInteractionEnabled = false
    r.record("disabledAncestor", root.hitTest(p, with: nil) == nil)
    root.isUserInteractionEnabled = true
    root.isHidden = true
    r.record("hiddenAncestor", root.hitTest(p, with: nil) == nil)
    root.isHidden = false
    child.backgroundColor = .clear
    r.record("clear", root.hitTest(p, with: nil) === child)
}

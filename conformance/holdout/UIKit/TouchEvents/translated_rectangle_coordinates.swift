// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_translated_rectangle_coordinates(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    root.bounds.origin = CGPoint(x: 40, y: 10)
    let child = UIView(frame: CGRect(x: 50, y: 20, width: 20, height: 20))
    root.addSubview(child)
    r.record("child", root.hitTest(CGPoint(x: 55, y: 25), with: nil) === child)
    r.record("outside", root.hitTest(CGPoint(x: 5, y: 5), with: nil) == nil)
    r.record("root", root.hitTest(CGPoint(x: 100, y: 70), with: nil) === root)
}

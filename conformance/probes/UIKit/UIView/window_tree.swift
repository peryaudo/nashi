// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_window_tree(_ r: Recorder) {
    let w = UIWindow(frame: CGRect(x: 10,y: 20,width: 200,height: 300))
    r.record("newWindowNil", w.window == nil)
    let a = UIView(), b = UIView()
    w.addSubview(a); a.addSubview(b)
    r.record("hidden", w.isHidden)
    r.record("root", w.window === w)
    r.record("rootParent", w.superview == nil)
    r.record("attached",[a.window === w,b.window === w])
    a.removeFromSuperview()
    r.record("removed",[a.window == nil,b.window == nil])
}

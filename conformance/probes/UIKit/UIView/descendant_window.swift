// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_descendant_window(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 10, y: 20, width: 200, height: 300))
    let child = UIView()
    window.addSubview(child)
    r.record("descendant", child.isDescendant(of: window))
}

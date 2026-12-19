// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIView_window_leaf_removal(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 15, y: 25, width: 160, height: 240))
    let parent = UIView()
    let leaf = UIView()
    window.addSubview(parent)
    parent.addSubview(leaf)

    r.record("attached", leaf.window === window)
    leaf.removeFromSuperview()
    r.record("leafDetached", leaf.window == nil)
    r.record("parentStillAttached", parent.window === window)
}

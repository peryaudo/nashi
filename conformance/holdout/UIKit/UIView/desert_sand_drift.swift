// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: remove_subtree
@MainActor
func probe_UIKit_UIView_desert_sand_drift(_ r: Recorder) {
    let v = UIView()
    let children = (0..<4).map { i -> UIView in
        let child = UIView()
        child.tag = i + 1
        return child
    }
    for child in children { v.addSubview(child) }
    let extra = UIView()
    extra.tag = 5
    children[2].addSubview(extra)
    children[2].removeFromSuperview()
    children[2].removeFromSuperview()
    r.record("views", v.subviews.map { $0.tag })
    r.record("layers", v.layer.sublayers?.map { layer in
        (children + [extra]).first { $0.layer === layer }?.tag ?? -1
    })
    r.record("detached", children[2].superview == nil)
    r.record("nested", extra.superview === children[2])
}

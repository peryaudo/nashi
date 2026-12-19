// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: descendant
@MainActor
func probe_UIKit_UIView_copper_leaf_pile(_ r: Recorder) {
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
    r.record("answers", [extra.isDescendant(of: extra), extra.isDescendant(of: children[2]), extra.isDescendant(of: v), v.isDescendant(of: extra), children[1].isDescendant(of: children[2]), extra.isDescendant(of: UIView())])
}

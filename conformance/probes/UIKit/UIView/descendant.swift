// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_descendant(_ r: Recorder) {
    let v = UIView()
    let children = (0..<4).map { i -> UIView in
        let child = UIView()
        child.tag = i + 1
        return child
    }
    for child in children { v.addSubview(child) }
    let extra = UIView()
    extra.tag = 5
    children[0].addSubview(extra)
    r.record("answers", [extra.isDescendant(of: extra), extra.isDescendant(of: children[0]), extra.isDescendant(of: v), v.isDescendant(of: extra), children[1].isDescendant(of: children[0]), extra.isDescendant(of: UIView())])
}

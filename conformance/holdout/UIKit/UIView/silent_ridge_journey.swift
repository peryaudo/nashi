// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: insert_existing_below_3
@MainActor
func probe_UIKit_UIView_silent_ridge_journey(_ r: Recorder) {
    let v = UIView()
    let children = (0..<4).map { i -> UIView in
        let child = UIView()
        child.tag = i + 11
        return child
    }
    for child in children { v.addSubview(child) }
    let extra = UIView()
    extra.tag = 15
    v.insertSubview(children[3], belowSubview: children[1])
    r.record("views", v.subviews.map { $0.tag })
    r.record("layers", v.layer.sublayers?.map { layer in
        (children + [extra]).first { $0.layer === layer }?.tag ?? -1
    })
}

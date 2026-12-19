// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_layer_tree_reorder(_ r: Recorder) {
    let v = UIView()
    let children = (0..<4).map { i -> UIView in
        let child = UIView()
        child.tag = i + 1
        return child
    }
    for child in children { v.addSubview(child) }
    let extra = UIView()
    extra.tag = 5
    v.layer.sublayers = Array((v.layer.sublayers ?? []).reversed())
    r.record("views", v.subviews.map { $0.tag })
    r.record("layers", v.layer.sublayers?.map { layer in
        (children + [extra]).first { $0.layer === layer }?.tag ?? -1
    })
    r.record("parent",children[1].superview === v)
}

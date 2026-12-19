// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_layer_reparent_lifetime(_ r: Recorder) {
    let a = UIView(), b = UIView()
    let bare = CALayer()
    b.layer.addSublayer(bare)
    for (label, destination) in [("direct", b.layer), ("bare", bare)] {
        weak var weakChild: UIView?
        autoreleasepool {
            let child = UIView()
            weakChild = child
            a.addSubview(child)
            destination.addSublayer(child.layer)
        }
        r.record(label + "alive", weakChild != nil)
        autoreleasepool {
            r.record(label + "oldParent", weakChild?.superview === a)
            r.record(label + "newParent", weakChild?.superview === b)
        }
    }
}

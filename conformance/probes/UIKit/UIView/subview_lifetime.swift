// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_subview_lifetime(_ r: Recorder) {
    let parent = UIView()
    weak var weakChild: UIView?
    autoreleasepool {
        let child = UIView()
        weakChild = child
        parent.addSubview(child)
    }
    r.record("retained",weakChild != nil)
    r.record("parent",weakChild?.superview === parent)
}

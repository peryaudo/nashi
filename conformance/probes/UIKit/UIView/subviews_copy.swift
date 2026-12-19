// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_subviews_copy(_ r: Recorder) {
    let v = UIView()
    let children = (0..<4).map { i -> UIView in
        let child = UIView()
        child.tag = i + 1
        return child
    }
    for child in children { v.addSubview(child) }
    let extra = UIView()
    extra.tag = 5
    let before = v.subviews
    v.addSubview(extra)
    r.record("before", before.map { $0.tag })
    r.record("after", v.subviews.map { $0.tag })
    r.record("identity", before[0] === children[0] && before[0].superview === v)
}

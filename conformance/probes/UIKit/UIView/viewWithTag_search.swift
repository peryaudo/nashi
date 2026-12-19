// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_viewWithTag_search(_ r: Recorder) {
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
    v.tag = 7
    r.record("self", v.viewWithTag(7) === v)
    r.record("deep", v.viewWithTag(5) === extra)
    r.record("missing", v.viewWithTag(99) == nil)
    r.record("ancestor", extra.viewWithTag(7) == nil)
    r.record("zero", UIView().viewWithTag(0) != nil)
}

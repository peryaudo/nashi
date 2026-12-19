// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_viewWithTag_duplicates(_ r: Recorder) {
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
    extra.tag = 20
    children[1].tag = 20
    r.record("depth", v.viewWithTag(20) === extra)
    children[0].tag = 20
    r.record("sibling", v.viewWithTag(20) === children[0])
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: viewWithTag_duplicates
@MainActor
func probe_UIKit_UIView_quiet_horizon_walk(_ r: Recorder) {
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
    extra.tag = 30
    children[1].tag = 30
    r.record("depth", v.viewWithTag(30) === extra)
    children[0].tag = 30
    r.record("sibling", v.viewWithTag(30) === children[0])
}

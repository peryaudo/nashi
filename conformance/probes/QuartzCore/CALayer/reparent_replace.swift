// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_reparent_replace(_ r: Recorder) {
    let parent = CALayer()
    let a = CALayer(), b = CALayer(), c = CALayer(), d = CALayer()
    let all = [a, b, c, d]
    func order(_ p: CALayer) -> [Int]? {
        p.sublayers?.map { child in all.firstIndex(where: { $0 === child }) ?? -1 }
    }
    parent.sublayers = [a, b, c]
    let other = CALayer()
    other.addSublayer(d)
    parent.replaceSublayer(b, with: d)
    r.record("order", order(parent))
    r.record("other", order(other))
    r.record("parent", d.superlayer === parent)
}

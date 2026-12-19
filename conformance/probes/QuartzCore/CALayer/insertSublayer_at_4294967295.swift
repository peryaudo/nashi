// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_insertSublayer_at_4294967295(_ r: Recorder) {
    let parent = CALayer()
    let a = CALayer(), b = CALayer(), c = CALayer(), d = CALayer()
    let all = [a, b, c, d]
    func order(_ p: CALayer) -> [Int]? {
        p.sublayers?.map { child in all.firstIndex(where: { $0 === child }) ?? -1 }
    }
    parent.sublayers = [a, b, c]
    parent.insertSublayer(d, at: 4294967295)
    r.record("order", order(parent))
    r.record("parent", d.superlayer === parent)
}

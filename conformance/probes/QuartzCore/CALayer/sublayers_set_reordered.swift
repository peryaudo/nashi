// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sublayers_set_reordered(_ r: Recorder) {
    let parent = CALayer()
    let a = CALayer(), b = CALayer(), c = CALayer(), d = CALayer()
    let all = [a, b, c, d]
    func order(_ p: CALayer) -> [Int]? {
        p.sublayers?.map { child in all.firstIndex(where: { $0 === child }) ?? -1 }
    }
    parent.sublayers = [a, b, c]
    parent.sublayers = [c, a, b]
    r.record("order", order(parent))
    r.record("parents", all.map { $0.superlayer === parent })
}

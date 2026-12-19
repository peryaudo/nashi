// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_removeFromSuperlayer_last(_ r: Recorder) {
    let parent = CALayer()
    let a = CALayer(), b = CALayer(), c = CALayer(), d = CALayer()
    let all = [a, b, c, d]
    func order(_ p: CALayer) -> [Int]? {
        p.sublayers?.map { child in all.firstIndex(where: { $0 === child }) ?? -1 }
    }
    parent.sublayers = [a]
    a.removeFromSuperlayer()
    r.record("order", order(parent))
    r.record("detached", a.superlayer == nil)
}

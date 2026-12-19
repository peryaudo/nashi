// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sublayers_remove_duplicate(_ r: Recorder) {
    let parent = CALayer(), a = CALayer(), b = CALayer()
    let all = [a, b]
    func order() -> [Int]? {
        parent.sublayers?.map { child in all.firstIndex(where: { $0 === child }) ?? -1 }
    }
    parent.sublayers = [a, a, b]
    r.record("before", order())
    a.removeFromSuperlayer()
    r.record("after", order())
    r.record("aDetached", a.superlayer == nil)
    r.record("aLinked", a.superlayer === parent)
    r.record("bLinked", b.superlayer === parent)
}

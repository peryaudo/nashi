// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sublayers_identity_snapshot(_ r: Recorder) {
    class TaggedLayer: CALayer {}
    let parent = CALayer(), child = TaggedLayer(), next = CALayer()
    parent.addSublayer(child)
    let saved = parent.sublayers
    parent.addSublayer(next)
    r.record("same", parent.sublayers?.first === child)
    r.record("parent", child.superlayer === parent)
    r.record("subclass", parent.sublayers?.first is TaggedLayer)
    r.record("savedCount", saved?.count)
    r.record("currentCount", parent.sublayers?.count)
}

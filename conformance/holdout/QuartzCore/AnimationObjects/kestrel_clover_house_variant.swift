// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Lantern: CAKeyframeAnimation, @unchecked Sendable {
    var label = "unlit"
}

@MainActor
func probe_QuartzCore_AnimationObjects_kestrel_clover_house_variant(_ r: Recorder) {
    let a = Lantern()
    a.label = "amber"
    a.values = [1]
    let c = a.copy()
    r.record("kind", c is Lantern)
    r.record("label", (c as? Lantern)?.label ?? "none")
    r.record("count", (c as? Lantern)?.values?.count ?? -1)
}

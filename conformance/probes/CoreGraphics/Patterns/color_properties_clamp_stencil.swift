// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_color_properties_clamp_stencil(_ r: Recorder) {
    var callbacks = CGPatternCallbacks(version: 0, drawPattern: { _, c in c.fill(CGRect(x: 0, y: 0, width: 8, height: 8)) }, releaseInfo: nil)
    func make(_ colored: Bool) -> CGPattern? {
        CGPattern(info: nil, bounds: CGRect(x: 0, y: 0, width: 16, height: 16), matrix: .identity, xStep: 16, yStep: 16, tiling: .constantSpacing, isColored: colored, callbacks: &callbacks)
    }
    guard let pattern = make(false) else { r.record("patternCreated", false); return }
    let space = CGColorSpace(patternBaseSpace: CGColorSpaceCreateDeviceRGB())!
    let color = CGColor(patternSpace: space, pattern: pattern, components: [1.5, -0.5, 0.5, 1])
    r.record("created", color != nil)
    if let color {
        r.record("samePattern", color.pattern === pattern)
        r.record("count", color.numberOfComponents)
        r.record("components", color.components?.map { Double($0) })
        r.record("alpha", Double(color.alpha))
        r.record("sameSpace", color.colorSpace == space)
    }
}

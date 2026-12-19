// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_color_equality(_ r: Recorder) {
    var callbacks = CGPatternCallbacks(version: 0, drawPattern: { _, c in c.fill(CGRect(x: 0, y: 0, width: 8, height: 8)) }, releaseInfo: nil)
    func make(_ colored: Bool) -> CGPattern? {
        CGPattern(info: nil, bounds: CGRect(x: 0, y: 0, width: 16, height: 16), matrix: .identity, xStep: 16, yStep: 16, tiling: .constantSpacing, isColored: colored, callbacks: &callbacks)
    }
    guard let first = make(true), let second = make(true) else { return }
    let space = CGColorSpace(patternBaseSpace: nil)!
    let a = CGColor(patternSpace: space, pattern: first, components: [1])!
    let b = CGColor(patternSpace: space, pattern: first, components: [1])!
    let c = CGColor(patternSpace: space, pattern: second, components: [1])!
    r.record("samePatternEqual", a == b)
    r.record("differentPatternEqual", a == c)
}

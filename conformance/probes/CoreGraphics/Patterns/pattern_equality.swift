// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_pattern_equality(_ r: Recorder) {
    var callbacks = CGPatternCallbacks(version: 0, drawPattern: { _, c in c.fill(CGRect(x: 0, y: 0, width: 8, height: 8)) }, releaseInfo: nil)
    func make(_ colored: Bool) -> CGPattern? {
        CGPattern(info: nil, bounds: CGRect(x: 0, y: 0, width: 16, height: 16), matrix: .identity, xStep: 16, yStep: 16, tiling: .constantSpacing, isColored: colored, callbacks: &callbacks)
    }
    guard let first = make(true), let second = make(true) else { return }
    r.record("selfEqual", first == first)
    r.record("otherEqual", first == second)
    r.record("selfHash", first.hashValue == first.hashValue)
}

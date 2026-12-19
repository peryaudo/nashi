// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_ash_pair_comparison(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [0.2, 0.35, 0.8, 1, 0.85, 0.65, 0.2, 1]
    let candidate = CGGradient(colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)
    guard let first = candidate,
          let second = CGGradient(colorSpace: space, colorComponents: components, locations: [0, 1], count: 2),
          let changed = CGGradient(colorSpace: space, colorComponents: [0.25, 0.35, 0.8, 1, 0.85, 0.65, 0.2, 1], locations: [0, 1], count: 2) else { return }
    r.record("self", first == first)
    r.record("same", first == second)
    r.record("different", first == changed)
    r.record("sameHash", first.hashValue == second.hashValue)
    r.record("differentHash", first.hashValue == changed.hashValue)
}

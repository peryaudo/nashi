// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_negative_count(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceRGB()
    let components: [CGFloat] = [0.15, 0.35, 0.8, 1, 0.85, 0.65, 0.2, 1]
    let candidate = CGGradient(colorSpace: space, colorComponents: components, locations: [0, 1], count: -1)
    r.record("created", candidate != nil)
}

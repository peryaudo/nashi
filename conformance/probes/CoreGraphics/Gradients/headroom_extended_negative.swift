// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_headroom_extended_negative(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
        let components: [CGFloat] = [0.15, 0.35, 0.8, 1, 0.85, 0.65, 0.2, 1]
        let candidate = CGGradient(headroom: -1, colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)
        r.record("created", candidate != nil)
        if let gradient = candidate { r.record("headroom", Double(gradient.contentHeadroom)) }
    }
}

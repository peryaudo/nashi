// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_headroom_default_extended_colors(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
        let values: [CGFloat] = [0.15, 0.35, 0.8, 1, 0.85, 0.65, 0.2, 1]
        let colors = (0..<2).map { index in
            CGColor(colorSpace: space, components: Array(values[(index * 4)..<(index * 4 + 4)]))!
        }
        let candidate = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: [0, 1])
        r.record("created", candidate != nil)
        if let gradient = candidate { r.record("headroom", Double(gradient.contentHeadroom)) }
    }
}

// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_cgcolor_getHue(_ r: Recorder) {
    let sources: [CGColor] = [
        CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0.2, 0.4, 0.6, 0.7])!,
        CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [0.2, 0.4, 0.6, 0.7])!,
        CGColor(colorSpace: CGColorSpace(name: CGColorSpace.extendedSRGB)!, components: [0.2, 0.4, 0.6, 0.7])!,
        CGColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7),
        CGColor(colorSpace: CGColorSpaceCreateDeviceGray(), components: [0.18, 0.7])!,
        CGColor(colorSpace: CGColorSpace(name: CGColorSpace.extendedGray)!, components: [0.18, 0.7])!,
        CGColor(colorSpace: CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!, components: [0.18, 0.7])!,
        CGColor(gray: 0.18, alpha: 0.7)
    ]
    for (index, source) in sources.enumerated() {
        let color = UIColor(cgColor: source)
        var v0: CGFloat = 11
        var v1: CGFloat = 12
        var v2: CGFloat = 13
        var v3: CGFloat = 14
        let ok = color.getHue(&v0, saturation: &v1, brightness: &v2, alpha: &v3)
        let values = [v0, v1, v2, v3]
        r.record(String(index) + ".success", ok)
        r.record(String(index) + ".values", values.map { Double($0) })
        r.record(String(index) + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
    }
}

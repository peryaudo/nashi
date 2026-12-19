// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_cgcolor_getWhite(_ r: Recorder) {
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
        let ok = color.getWhite(&v0, alpha: &v1)
        let values = [v0, v1]
        r.record(String(index) + ".success", ok)
        r.record(String(index) + ".values", values.map { Double($0) })
        r.record(String(index) + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
    }
}

// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_cgcolor_preservation(_ r: Recorder) {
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
        let quartz = color.cgColor
        r.record(String(index) + ".space", quartz.colorSpace?.name as String?)
        r.record(String(index) + ".count", quartz.numberOfComponents)
        r.record(String(index) + ".components", quartz.components?.map { Double($0) })
        r.record(String(index) + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(String(index) + ".alpha", Double(quartz.alpha))
        r.record(String(index) + ".identical", source === quartz)
        r.record(String(index) + ".equal", source == quartz)
    }
}

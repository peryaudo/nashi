// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_baskets_near_market(_ r: Recorder) {
    let sources: [CGColor] = [
        CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0.61, 0.23, 0.91, 0.42])!,
        CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [0.61, 0.23, 0.91, 0.42])!,
        CGColor(colorSpace: CGColorSpace(name: CGColorSpace.extendedSRGB)!, components: [0.61, 0.23, 0.91, 0.42])!,
        CGColor(red: 0.61, green: 0.23, blue: 0.91, alpha: 0.42),
        CGColor(colorSpace: CGColorSpaceCreateDeviceGray(), components: [0.28, 0.42])!,
        CGColor(colorSpace: CGColorSpace(name: CGColorSpace.extendedGray)!, components: [0.28, 0.42])!,
        CGColor(colorSpace: CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!, components: [0.28, 0.42])!,
        CGColor(gray: 0.28, alpha: 0.42)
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

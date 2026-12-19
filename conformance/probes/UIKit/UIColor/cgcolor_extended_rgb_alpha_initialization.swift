// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_cgcolor_extended_rgb_alpha_initialization(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let base = CGColor(colorSpace: space, components: [-0.25, 0.4, 1.3, 0.7])!
    let inputs: [CGFloat] = [-0.5, 1.5, .nan]
    for (index, input) in inputs.enumerated() {
        let key = String(index)
        let source = base.copy(alpha: input)
        r.record(key + ".sourceBits", source?.components?.map { String(Double($0).bitPattern, radix: 16) })
        guard let source = source else { continue }
        let color = UIColor(cgColor: source)
        let quartz = color.cgColor
        r.record(key + ".space", quartz.colorSpace?.name as String?)
        r.record(key + ".components", quartz.components?.map { Double($0) })
        r.record(key + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".alpha", Double(quartz.alpha))
        r.record(key + ".alphaBits", String(Double(quartz.alpha).bitPattern, radix: 16))
        r.record(key + ".identical", source === quartz)
        var redAlpha: CGFloat = 11
        var whiteAlpha: CGFloat = 12
        var hueAlpha: CGFloat = 13
        r.record(key + ".getRed", color.getRed(nil, green: nil, blue: nil, alpha: &redAlpha))
        r.record(key + ".getWhite", color.getWhite(nil, alpha: &whiteAlpha))
        r.record(key + ".getHue", color.getHue(nil, saturation: nil, brightness: nil, alpha: &hueAlpha))
        r.record(key + ".getterAlphaBits", [redAlpha, whiteAlpha, hueAlpha].map { String(Double($0).bitPattern, radix: 16) })
    }
}

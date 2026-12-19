// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_description_cgcolor_alpha(_ r: Recorder) {
    let rgb: [CGFloat] = [0.2, 0.4, 0.6, 0.7]
    let gray: [CGFloat] = [0.18, 0.7]
    let spaces: [(String, CGColorSpace, [CGFloat])] = [
        ("extendedSRGB", CGColorSpace(name: CGColorSpace.extendedSRGB)!, rgb),
        ("extendedGray", CGColorSpace(name: CGColorSpace.extendedGray)!, gray),
        ("sRGB", CGColorSpace(name: CGColorSpace.sRGB)!, rgb),
        ("linearRGB", CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)!, rgb),
        ("linearGray", CGColorSpace(name: "kCGColorSpaceExtendedLinearGray" as CFString)!, gray)
    ]
    let alphas: [(String, CGFloat)] = [("below", -0.5), ("above", 1.5), ("nan", .nan)]
    for (spaceName, space, components) in spaces {
        let base = CGColor(colorSpace: space, components: components)!
        for (alphaName, alpha) in alphas {
            let source = base.copy(alpha: alpha)!
            let color = UIColor(cgColor: source)
            let key = spaceName + "." + alphaName
            r.record(key + ".sourceAlphaBits", String(Double(source.alpha).bitPattern, radix: 16))
            r.record(key + ".quartzAlphaBits", String(Double(color.cgColor.alpha).bitPattern, radix: 16))
            for (name, value) in [("description", color.description), ("debug", color.debugDescription)] {
                let containsAddress = value.range(of: "0x[0-9a-fA-F]+", options: .regularExpression) != nil
                r.record(key + "." + name + ".containsAddress", containsAddress)
                if !containsAddress { r.record(key + "." + name, value) }
            }
        }
    }
}

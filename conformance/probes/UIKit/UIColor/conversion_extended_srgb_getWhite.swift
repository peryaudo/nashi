// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_conversion_extended_srgb_getWhite(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let destination = CGColorSpace(name: CGColorSpace.extendedGray)!
    let linearRGB = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)
    r.record("linearRGBSpace", linearRGB?.name as String?)
    let linearGray = CGColorSpace(name: "kCGColorSpaceExtendedLinearGray" as CFString)
    r.record("linearGraySpace", linearGray?.name as String?)
    var values: [[CGFloat]] = [
        [1, 0, 0], [0, 1, 0], [0, 0, 1],
        [0.2, 0.4, 0.6], [0.1, 0.3, 0.9], [0.9, 0.1, 0.3],
        [0.3, 0.9, 0.1], [0.5, 0.5, 0.5], [0.18, 0.18, 0.18],
        [0.125, 0.5, 0.875], [0.01, 0.03, 0.05]
    ]
    let anchor: Float = 0.04045
    for value in [anchor.nextDown.nextDown, anchor.nextDown, anchor, anchor.nextUp, anchor.nextUp.nextUp] {
        values.append([CGFloat(value), 0.25, 0.625])
        values.append([CGFloat(value), CGFloat(value), CGFloat(value)])
    }
    values += [[-0.2, 0.5, 1.3], [1.5, 0.5, 0.2]]
    func bits(_ color: CGColor?) -> [String]? {
        color?.components?.map { String(Double($0).bitPattern, radix: 16) }
    }
    for (index, components) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: components + [0.37])!
        let color = UIColor(cgColor: original)
        let key = String(index)
        r.record(key + ".inputBits", bits(original))
        r.record(key + ".storedBits", bits(color.cgColor))
        let direct = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let linear = linearRGB.flatMap { original.converted(to: $0, intent: .defaultIntent, options: nil) }
        let staged = linear?.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record(key + ".directBits", bits(direct))
        r.record(key + ".linearRGBBits", bits(linear))
        r.record(key + ".linearRGBValues", linear?.components?.map { Double($0) })
        r.record(key + ".stagedBits", bits(staged))
        let directLinearGray = linearGray.flatMap { original.converted(to: $0, intent: .defaultIntent, options: nil) }
        let stagedLinearGray = linearGray.flatMap { space in
            linear?.converted(to: space, intent: .defaultIntent, options: nil)
        }
        let viaDirectGray = directLinearGray?.converted(to: destination, intent: .defaultIntent, options: nil)
        let viaBoth = stagedLinearGray?.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record(key + ".directLinearGrayBits", bits(directLinearGray))
        r.record(key + ".directLinearGrayValues", directLinearGray?.components?.map { Double($0) })
        r.record(key + ".stagedLinearGrayBits", bits(stagedLinearGray))
        r.record(key + ".stagedLinearGrayValues", stagedLinearGray?.components?.map { Double($0) })
        r.record(key + ".viaDirectGrayBits", bits(viaDirectGray))
        r.record(key + ".viaBothBits", bits(viaBoth))
        var white: CGFloat = 11
        var alpha: CGFloat = 12
        let ok = color.getWhite(&white, alpha: &alpha)
        let output = [white, alpha]
        r.record(key + ".success", ok)
        r.record(key + ".getterValues", output.map { Double($0) })
        r.record(key + ".getterBits", output.map { String(Double($0).bitPattern, radix: 16) })
    }
}

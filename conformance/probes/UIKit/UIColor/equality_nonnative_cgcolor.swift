// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_equality_nonnative_cgcolor(_ r: Recorder) {
    func compare(_ key: String, _ firstSource: CGColor, _ secondSource: CGColor) {
        let first = UIColor(cgColor: firstSource)
        let second = UIColor(cgColor: secondSource)
        r.record(key + ".firstBits", firstSource.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".secondBits", secondSource.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".equal", first == second)
        r.record(key + ".isEqual", first.isEqual(second))
        r.record(key + ".reverse", second.isEqual(first))
        if first == second {
            r.record(key + ".hashEqual", first.hash == second.hash)
            r.record(key + ".hashValueEqual", first.hashValue == second.hashValue)
        }
        r.record(key + ".setCount", Set([first, second]).count)
    }

    let deviceRGB = CGColorSpaceCreateDeviceRGB()
    let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!
    let deviceGray = CGColorSpaceCreateDeviceGray()
    let gammaGray = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    let linearRGB = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)!
    let linearGray = CGColorSpace(name: "kCGColorSpaceExtendedLinearGray" as CFString)!
    let genericRGB = CGColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7).colorSpace!
    let genericGray = CGColor(gray: 0.18, alpha: 0.7).colorSpace!
    let rgb: [CGFloat] = [0.2, 0.4, 0.6, 0.7]
    let gray: [CGFloat] = [0.18, 0.7]
    let spaces: [(String, CGColorSpace, [CGFloat])] = [
        ("deviceRGB", deviceRGB, rgb), ("sRGB", sRGB, rgb),
        ("genericRGB", genericRGB, rgb), ("linearRGB", linearRGB, rgb),
        ("deviceGray", deviceGray, gray), ("gammaGray", gammaGray, gray),
        ("genericGray", genericGray, gray), ("linearGray", linearGray, gray)
    ]
    for (name, space, components) in spaces {
        func make(_ firstComponent: CGFloat) -> CGColor {
            var values = components
            values[0] = firstComponent
            return CGColor(colorSpace: space, components: values)!
        }
        compare(name + ".equalComponents", make(components[0]), make(components[0]))
        compare(name + ".differentComponents", make(components[0]), make(0.8))
        compare(name + ".signedZero", make(0.0), make(-0.0))
        let sharedNaN = make(.nan)
        compare(name + ".sharedNaN", sharedNaN, sharedNaN)
        compare(name + ".separateNaN", sharedNaN, make(.nan))
    }
    compare("crossRGB", CGColor(colorSpace: deviceRGB, components: rgb)!, CGColor(colorSpace: sRGB, components: rgb)!)
    compare("crossGray", CGColor(colorSpace: deviceGray, components: gray)!, CGColor(colorSpace: gammaGray, components: gray)!)
}

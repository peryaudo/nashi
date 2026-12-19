// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_cgcolor_extended_rgb_clamped_alpha_equality(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let base = CGColor(colorSpace: space, components: [-0.25, 0.4, 1.3, 0.7])!
    func makeColor(_ alpha: CGFloat) -> UIColor {
        UIColor(cgColor: base.copy(alpha: alpha)!)
    }
    func recordGetterAlphas(_ color: UIColor, _ key: String) {
        var redAlpha: CGFloat = 17
        var whiteAlpha: CGFloat = 18
        var hueAlpha: CGFloat = 19
        let redOK = color.getRed(nil, green: nil, blue: nil, alpha: &redAlpha)
        let whiteOK = color.getWhite(nil, alpha: &whiteAlpha)
        let hueOK = color.getHue(nil, saturation: nil, brightness: nil, alpha: &hueAlpha)
        r.record(key + ".success", [redOK, whiteOK, hueOK])
        r.record(key + ".alphas", [redAlpha, whiteAlpha, hueAlpha].map { Double($0) })
    }
    let inputs: [(CGFloat, CGFloat)] = [
        (-0.5, -0.25), (-0.5, 0), (1.5, 2), (1.5, 1),
        (-0.5, -0.5), (1.5, 1.5), (-0.5, 1.5)
    ]
    for (index, input) in inputs.enumerated() {
        let first = makeColor(input.0)
        let second = makeColor(input.1)
        let firstQuartz = first.cgColor
        let secondQuartz = second.cgColor
        let key = String(index)
        recordGetterAlphas(first, key + ".firstGetter")
        recordGetterAlphas(second, key + ".secondGetter")
        r.record(key + ".quartzAlphas", [firstQuartz.alpha, secondQuartz.alpha].map { Double($0) })
        r.record(key + ".quartzEqual", firstQuartz == secondQuartz)
        r.record(key + ".equal", first == second)
        r.record(key + ".isEqual", first.isEqual(second))
        r.record(key + ".reverseEqual", second.isEqual(first))
        r.record(key + ".hashEqual", first.hash == second.hash)
        r.record(key + ".hashValueEqual", first.hashValue == second.hashValue)
        r.record(key + ".setCount", Set([first, second]).count)
    }
}

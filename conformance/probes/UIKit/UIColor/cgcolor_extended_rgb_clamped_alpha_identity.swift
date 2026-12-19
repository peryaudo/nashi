// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_cgcolor_extended_rgb_clamped_alpha_identity(_ r: Recorder) {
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
    let inputs: [(CGFloat, CGFloat, CGFloat)] = [
        (-0.5, 0, -0.25), (-0.25, 0, -0.5),
        (1.5, 1, 2), (2, 1, 1.5)
    ]
    for (index, input) in inputs.enumerated() {
        let original = makeColor(input.0)
        let originalQuartz = original.cgColor
        let key = String(index)
        recordGetterAlphas(original, key + ".originalGetter")
        r.record(key + ".originalQuartzAlpha", Double(originalQuartz.alpha))
        for (label, alpha) in [("original", input.0), ("clamped", input.1), ("other", input.2)] {
            let changed = original.withAlphaComponent(alpha)
            let changedQuartz = changed.cgColor
            let prefix = key + "." + label
            r.record(prefix + ".identical", original === changed)
            r.record(prefix + ".equal", original == changed)
            recordGetterAlphas(changed, prefix + ".getter")
            r.record(prefix + ".quartzAlpha", Double(changedQuartz.alpha))
            r.record(prefix + ".quartzEqual", originalQuartz == changedQuartz)
        }
    }
}

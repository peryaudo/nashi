// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_letters_inside_envelope(_ r: Recorder) {
    let inputs: [(String, [CGFloat])] = [
        ("kCGColorSpaceExtendedLinearSRGB", [-0.18, 0.61, 1.25, 0.41]),
        ("kCGColorSpaceExtendedLinearGray", [1.25, 0.41])
    ]
    for (spaceName, components) in inputs {
        let space = CGColorSpace(name: spaceName as CFString)!
        let source = CGColor(colorSpace: space, components: components)!
        let color = UIColor(cgColor: source)
        for (name, value) in [("description", color.description), ("debug", color.debugDescription)] {
            let containsAddress = value.range(of: "0x[0-9a-fA-F]+", options: .regularExpression) != nil
            r.record(spaceName + "." + name + ".containsAddress", containsAddress)
            if !containsAddress { r.record(spaceName + "." + name, value) }
        }
    }
}

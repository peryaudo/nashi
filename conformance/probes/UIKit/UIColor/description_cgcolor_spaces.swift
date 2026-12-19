// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_description_cgcolor_spaces(_ r: Recorder) {
    let sources: [(String, CGColor)] = [
        ("deviceRGB", CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0.2, 0.4, 0.6, 0.7])!),
        ("sRGB", CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [0.2, 0.4, 0.6, 0.7])!),
        ("extendedSRGB", CGColor(colorSpace: CGColorSpace(name: CGColorSpace.extendedSRGB)!, components: [0.2, 0.4, 0.6, 0.7])!),
        ("genericRGB", CGColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7)),
        ("deviceGray", CGColor(colorSpace: CGColorSpaceCreateDeviceGray(), components: [0.18, 0.7])!),
        ("extendedGray", CGColor(colorSpace: CGColorSpace(name: CGColorSpace.extendedGray)!, components: [0.18, 0.7])!),
        ("gammaGray", CGColor(colorSpace: CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!, components: [0.18, 0.7])!),
        ("genericGray", CGColor(gray: 0.18, alpha: 0.7))
    ]
    for (key, source) in sources {
        let color = UIColor(cgColor: source)
        for (name, value) in [("description", color.description), ("debug", color.debugDescription)] {
            let containsAddress = value.range(of: "0x[0-9a-fA-F]+", options: .regularExpression) != nil
            r.record(key + "." + name + ".containsAddress", containsAddress)
            if !containsAddress { r.record(key + "." + name, value) }
        }
    }
}

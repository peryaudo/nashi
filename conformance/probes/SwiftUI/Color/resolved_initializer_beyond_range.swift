// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

private func components(_ c: Color.Resolved) -> [Double] {
    [Double(c.red), Double(c.green), Double(c.blue), Double(c.opacity)]
}

private func linearComponents(_ c: Color.Resolved) -> [Double] {
    [Double(c.linearRed), Double(c.linearGreen), Double(c.linearBlue), Double(c.opacity)]
}

@MainActor
func probe_SwiftUI_Color_resolved_initializer_beyond_range(_ r: Recorder) {
    for (name, space) in [("encoded", Color.RGBColorSpace.sRGB), ("linear", .sRGBLinear)] {
        let value = Color.Resolved(colorSpace: space, red: -0.5, green: 1.5, blue: 0.5, opacity: 1.5)
        r.record(name + ".encoded", components(value))
        r.record(name + ".linear", linearComponents(value))
    }
}

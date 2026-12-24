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

private func environment(_ scheme: ColorScheme) -> EnvironmentValues {
    var values = EnvironmentValues()
    values.colorScheme = scheme
    return values
}

private func bits(_ c: Color.Resolved) -> [String] {
    [c.red, c.green, c.blue, c.opacity, c.linearRed, c.linearGreen, c.linearBlue]
        .map { String($0.bitPattern, radix: 16) }
}

@MainActor
func probe_SwiftUI_Color_hsb_beside_uicolor(_ r: Recorder) {
    for (index, hue) in [0.07, 0.41, 0.74].enumerated() {
        let own = Color(hue: hue, saturation: 0.6, brightness: 0.8)
        let other = Color(uiColor: UIColor(hue: CGFloat(hue), saturation: 0.6, brightness: 0.8, alpha: 1))
        r.record(String(index) + ".own", bits(own.resolve(in: environment(.light))))
        r.record(String(index) + ".uicolor", bits(other.resolve(in: environment(.light))))
    }
}

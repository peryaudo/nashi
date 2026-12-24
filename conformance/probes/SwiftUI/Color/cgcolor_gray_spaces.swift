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

@MainActor
private func observe(_ r: Recorder, _ key: String, _ color: Color) {
    let resolved = color.resolve(in: environment(.light))
    r.record(key + ".encoded", components(resolved))
    r.record(key + ".linear", linearComponents(resolved))
}

@MainActor
func probe_SwiftUI_Color_cgcolor_gray_spaces(_ r: Recorder) {
    observe(r, "plain", Color(cgColor: CGColor(gray: 0.3, alpha: 0.5)))
    let names: [(String, CFString)] = [("extended", CGColorSpace.extendedGray), ("linear", CGColorSpace.linearGray)]
    for (name, spaceName) in names {
        let source = CGColor(colorSpace: CGColorSpace(name: spaceName)!, components: [0.3, 0.5])!
        observe(r, name, Color(cgColor: source))
    }
}

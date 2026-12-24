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
func probe_SwiftUI_Color_default_environment_resolution(_ r: Recorder) {
    let cases: [(String, Color)] = [("primary", .primary), ("secondary", .secondary), ("blue", .blue), ("gray", .gray)]
    for (name, color) in cases {
        r.record(name, components(color.resolve(in: EnvironmentValues())))
    }
}

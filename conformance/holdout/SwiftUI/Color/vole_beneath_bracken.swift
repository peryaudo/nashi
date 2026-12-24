// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

private func compare(_ r: Recorder, _ key: String, _ first: Color, _ second: Color) {
    r.record(key + ".equal", first == second)
    r.record(key + ".sameHash", first.hashValue == second.hashValue)
}

@MainActor
func probe_SwiftUI_Color_vole_beneath_bracken(_ r: Recorder) {
    compare(r, "gray", Color(white: 0.25), Color(.sRGB, red: 0.25, green: 0.25, blue: 0.25))
    compare(r, "platform", Color(red: 0.1, green: 0.9, blue: 0.3), Color(uiColor: UIColor(red: 0.1, green: 0.9, blue: 0.3, alpha: 1)))
    compare(r, "named", Color.green, Color(uiColor: .systemGreen))
    compare(r, "secondaryLabel", Color.secondary, Color(uiColor: .secondaryLabel))
    compare(r, "repeated", Color.mint, Color.mint)
    compare(r, "faded", Color.mint.opacity(0.2), Color.mint.opacity(0.2))
}

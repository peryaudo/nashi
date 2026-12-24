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
func probe_SwiftUI_Color_equality_of_named_colors(_ r: Recorder) {
    compare(r, "same", Color.blue, Color.blue)
    compare(r, "other", Color.blue, Color.indigo)
    compare(r, "fixedRed", Color.red, Color(uiColor: .red))
    compare(r, "systemRed", Color.red, Color(uiColor: .systemRed))
    compare(r, "black", Color.black, Color(white: 0))
    compare(r, "white", Color.white, Color(white: 1))
    compare(r, "clear", Color.clear, Color(white: 0, opacity: 0))
    compare(r, "primaryLabel", Color.primary, Color(uiColor: .label))
    compare(r, "accent", Color.accentColor, Color.blue)
}

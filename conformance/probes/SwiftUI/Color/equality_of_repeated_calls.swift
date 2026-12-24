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
func probe_SwiftUI_Color_equality_of_repeated_calls(_ r: Recorder) {
    compare(r, "rgb", Color(red: 0.2, green: 0.4, blue: 0.6), Color(red: 0.2, green: 0.4, blue: 0.6))
    compare(r, "different", Color(red: 0.2, green: 0.4, blue: 0.6), Color(red: 0.2, green: 0.4, blue: 0.61))
    compare(r, "opacity", Color(white: 0.5), Color(white: 0.5, opacity: 0.9))
    compare(r, "hsb", Color(hue: 0.3, saturation: 0.6, brightness: 0.8), Color(hue: 0.3, saturation: 0.6, brightness: 0.8))
}

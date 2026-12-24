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
func probe_SwiftUI_Color_equality_across_spaces(_ r: Recorder) {
    compare(r, "whiteRGB", Color(white: 0.5), Color(red: 0.5, green: 0.5, blue: 0.5))
    compare(r, "linear", Color(.sRGB, white: 1), Color(.sRGBLinear, white: 1))
    compare(r, "wide", Color(.sRGB, white: 0), Color(.displayP3, white: 0))
    compare(r, "hsbRGB", Color(hue: 0, saturation: 1, brightness: 1), Color(red: 1, green: 0, blue: 0))
}

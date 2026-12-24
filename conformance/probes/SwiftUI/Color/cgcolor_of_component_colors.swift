// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

private func observeCG(_ r: Recorder, _ key: String, _ color: CGColor?) {
    r.record(key + ".present", color != nil)
    guard let color else { return }
    r.record(key + ".space", color.colorSpace?.name.map { $0 as String })
    r.record(key + ".components", color.components?.map { Double($0) })
}

@MainActor
func probe_SwiftUI_Color_cgcolor_of_component_colors(_ r: Recorder) {
    observeCG(r, "encoded", Color(.sRGB, red: 0.2, green: 0.4, blue: 0.6).cgColor)
    observeCG(r, "linear", Color(.sRGBLinear, red: 0.2, green: 0.4, blue: 0.6).cgColor)
    observeCG(r, "wide", Color(.displayP3, red: 0.2, green: 0.4, blue: 0.6).cgColor)
    observeCG(r, "white", Color(white: 0.3).cgColor)
    observeCG(r, "hsb", Color(hue: 0.3, saturation: 0.6, brightness: 0.8).cgColor)
}

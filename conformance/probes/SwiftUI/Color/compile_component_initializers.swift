// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_compile_component_initializers(_ r: Recorder) {
    let _: (Color.RGBColorSpace, Double, Double, Double, Double) -> Color = { Color($0, red: $1, green: $2, blue: $3, opacity: $4) }
    let _: () -> Color = { Color(red: 0, green: 0, blue: 0) }
    let _: (Color.RGBColorSpace, Double, Double) -> Color = { Color($0, white: $1, opacity: $2) }
    let _: () -> Color = { Color(white: 0) }
    let _: (Double, Double, Double, Double) -> Color = { Color(hue: $0, saturation: $1, brightness: $2, opacity: $3) }
    let _: () -> Color = { Color(hue: 0, saturation: 0, brightness: 0) }
    r.record("compiles", true)
}

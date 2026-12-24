// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_compile_operations(_ r: Recorder) {
    let _: (Color, Double) -> Color = { $0.opacity($1) }
    let _: (Color, Color, Double) -> Color = { $0.mix(with: $1, by: $2) }
    let _: (Color, Color, Double) -> Color = { $0.mix(with: $1, by: $2, in: Gradient.ColorSpace.device) }
    let _: (Color, Color, Double) -> Color = { $0.mix(with: $1, by: $2, in: .perceptual) }
    let _: (Color, Double) -> Color = { $0.exposureAdjust($1) }
    let _: (Color, Double?) -> Color = { $0.headroom($1) }
    let _: (Color, EnvironmentValues) -> Color.Resolved = { $0.resolve(in: $1) }
    r.record("compiles", true)
}

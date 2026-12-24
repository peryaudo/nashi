// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Canvas_compile_shading(_ r: Recorder) {
    func isSendable<T: Sendable>(_: T.Type) {}
    func isSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    let reference = { (gradient: Gradient, point: CGPoint) in
        typealias Shading = GraphicsContext.Shading
        let _: [Shading] = [
            Shading.color(Color.red),
            Shading.color(red: 0, green: 0, blue: 0),
            Shading.color(Color.RGBColorSpace.displayP3, red: 0, green: 0, blue: 0, opacity: 1),
            Shading.color(white: 0),
            Shading.color(Color.RGBColorSpace.sRGBLinear, white: 0, opacity: 1),
            Shading.linearGradient(gradient, startPoint: point, endPoint: point),
            Shading.linearGradient(gradient, startPoint: point, endPoint: point, options: .mirror),
            Shading.radialGradient(gradient, center: point, startRadius: CGFloat(0), endRadius: CGFloat(1)),
            Shading.radialGradient(gradient, center: point, startRadius: 0, endRadius: 1, options: .repeat),
            Shading.conicGradient(gradient, center: point),
            Shading.conicGradient(gradient, center: point, angle: Angle(), options: .linearColor),
            Shading.style(HierarchicalShapeStyle.secondary),
            Shading.foreground,
        ]
        isSendable(Shading.self)
        isSendableMetatype(Shading.self)
    }
    _ = reference
    r.record("compiles", true)
}

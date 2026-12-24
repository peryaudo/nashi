// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Canvas_compile_graphics_context(_ r: Recorder) {
    let reference = { (context: inout GraphicsContext, path: Path, shading: GraphicsContext.Shading) in
        let opacity: Double = context.opacity
        context.opacity = opacity
        let mode: GraphicsContext.BlendMode = context.blendMode
        context.blendMode = mode
        let transform: CGAffineTransform = context.transform
        context.transform = transform
        let _: CGRect = context.clipBoundingRect
        context.scaleBy(x: CGFloat(1), y: CGFloat(1))
        context.translateBy(x: CGFloat(1), y: CGFloat(1))
        context.rotate(by: Angle())
        context.concatenate(transform)
        context.clip(to: path)
        context.clip(to: path, style: FillStyle(), options: GraphicsContext.ClipOptions())
        context.clipToLayer { layer in layer.opacity = 1 }
        context.clipToLayer(opacity: 0.5, options: .inverse) { layer in layer.opacity = 1 }
        context.drawLayer { layer in layer.opacity = 1 }
        context.fill(path, with: shading)
        context.fill(path, with: shading, style: FillStyle())
        context.stroke(path, with: shading)
        context.stroke(path, with: shading, lineWidth: CGFloat(2))
        context.stroke(path, with: shading, style: StrokeStyle())
    }
    _ = reference
    r.record("compiles", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Canvas_compile_resolved(_ r: Recorder) {
    let reference = { (context: inout GraphicsContext, image: Image, text: Text, point: CGPoint, rect: CGRect) in
        var resolvedImage: GraphicsContext.ResolvedImage = context.resolve(image)
        var resolvedText: GraphicsContext.ResolvedText = context.resolve(text)
        let _: CGSize = resolvedImage.size
        let _: CGFloat = resolvedImage.baseline
        let _: GraphicsContext.Shading? = resolvedImage.shading
        resolvedImage.shading = nil
        let _: GraphicsContext.Shading = resolvedText.shading
        resolvedText.shading = GraphicsContext.Shading.foreground
        let area: CGSize = resolvedText.measure(in: CGSize(width: 1, height: 1))
        let _: CGFloat = resolvedText.firstBaseline(in: area)
        let _: CGFloat = resolvedText.lastBaseline(in: area)
        context.draw(resolvedImage, in: rect)
        context.draw(resolvedImage, in: rect, style: FillStyle())
        context.draw(image, in: rect)
        context.draw(image, in: rect, style: FillStyle())
        context.draw(resolvedImage, at: point)
        context.draw(resolvedImage, at: point, anchor: UnitPoint.topLeading)
        context.draw(image, at: point)
        context.draw(image, at: point, anchor: UnitPoint.top)
        context.draw(resolvedText, at: point)
        context.draw(resolvedText, at: point, anchor: UnitPoint.leading)
        context.draw(text, at: point)
        context.draw(text, at: point, anchor: UnitPoint.bottom)
        context.draw(resolvedText, in: rect)
        context.draw(text, in: rect)
    }
    _ = reference
    r.record("compiles", true)
}

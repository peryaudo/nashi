// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Canvas_compile_filters(_ r: Recorder) {
    func isSendable<T: Sendable>(_: T.Type) {}
    func isSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    let reference = { (context: inout GraphicsContext) in
        typealias Filter = GraphicsContext.Filter
        context.addFilter(Filter.blur(radius: CGFloat(1)))
        context.addFilter(Filter.blur(radius: 1, options: .opaque), options: GraphicsContext.FilterOptions.linearColor)
        context.addFilter(Filter.shadow(radius: CGFloat(1)))
        context.addFilter(Filter.shadow(color: Color.black, radius: 1, x: CGFloat(1), y: CGFloat(1),
                                        blendMode: GraphicsContext.BlendMode.normal, options: GraphicsContext.ShadowOptions.shadowOnly))
        isSendable(Filter.self)
        isSendableMetatype(Filter.self)
    }
    _ = reference
    r.record("compiles", true)
}

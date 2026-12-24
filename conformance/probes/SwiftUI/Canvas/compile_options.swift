// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Canvas_compile_options(_ r: Recorder) {
    func isBitwise<T: BitwiseCopyable>(_: T.Type) {}
    func isEquatable<T: Equatable>(_: T.Type) {}
    func isRaw<T: RawRepresentable>(_: T.Type) {}
    func isSendable<T: Sendable>(_: T.Type) {}
    func isSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    func isSet<T: SetAlgebra>(_: T.Type) {}
    func isOptions<T: OptionSet>(_: T.Type) {}
    func isLiteral<T: ExpressibleByArrayLiteral>(_: T.Type) {}
    let reference = {
        let _: [GraphicsContext.ClipOptions] = [.inverse]
        let _: [GraphicsContext.GradientOptions] = [.repeat, .mirror, .linearColor]
        let _: [GraphicsContext.FilterOptions] = [.linearColor]
        let _: [GraphicsContext.BlurOptions] = [.opaque, .dithersResult]
        let _: [GraphicsContext.ShadowOptions] = [.shadowAbove, .shadowOnly, .invertsAlpha, .disablesGroup]
        isBitwise(GraphicsContext.ClipOptions.self)
        isEquatable(GraphicsContext.ClipOptions.self)
        isRaw(GraphicsContext.ClipOptions.self)
        isSet(GraphicsContext.ClipOptions.self)
        isOptions(GraphicsContext.ClipOptions.self)
        isLiteral(GraphicsContext.ClipOptions.self)
        isSendable(GraphicsContext.ClipOptions.self)
        isSendableMetatype(GraphicsContext.ClipOptions.self)
        let _ = GraphicsContext.ClipOptions(rawValue: 0).rawValue
        isBitwise(GraphicsContext.GradientOptions.self)
        isEquatable(GraphicsContext.GradientOptions.self)
        isRaw(GraphicsContext.GradientOptions.self)
        isSet(GraphicsContext.GradientOptions.self)
        isOptions(GraphicsContext.GradientOptions.self)
        isLiteral(GraphicsContext.GradientOptions.self)
        isSendable(GraphicsContext.GradientOptions.self)
        isSendableMetatype(GraphicsContext.GradientOptions.self)
        let _ = GraphicsContext.GradientOptions(rawValue: 0).rawValue
        isBitwise(GraphicsContext.FilterOptions.self)
        isEquatable(GraphicsContext.FilterOptions.self)
        isRaw(GraphicsContext.FilterOptions.self)
        isSet(GraphicsContext.FilterOptions.self)
        isOptions(GraphicsContext.FilterOptions.self)
        isLiteral(GraphicsContext.FilterOptions.self)
        isSendable(GraphicsContext.FilterOptions.self)
        isSendableMetatype(GraphicsContext.FilterOptions.self)
        let _ = GraphicsContext.FilterOptions(rawValue: 0).rawValue
        isBitwise(GraphicsContext.BlurOptions.self)
        isEquatable(GraphicsContext.BlurOptions.self)
        isRaw(GraphicsContext.BlurOptions.self)
        isSet(GraphicsContext.BlurOptions.self)
        isOptions(GraphicsContext.BlurOptions.self)
        isLiteral(GraphicsContext.BlurOptions.self)
        isSendable(GraphicsContext.BlurOptions.self)
        isSendableMetatype(GraphicsContext.BlurOptions.self)
        let _ = GraphicsContext.BlurOptions(rawValue: 0).rawValue
        isBitwise(GraphicsContext.ShadowOptions.self)
        isEquatable(GraphicsContext.ShadowOptions.self)
        isRaw(GraphicsContext.ShadowOptions.self)
        isSet(GraphicsContext.ShadowOptions.self)
        isOptions(GraphicsContext.ShadowOptions.self)
        isLiteral(GraphicsContext.ShadowOptions.self)
        isSendable(GraphicsContext.ShadowOptions.self)
        isSendableMetatype(GraphicsContext.ShadowOptions.self)
        let _ = GraphicsContext.ShadowOptions(rawValue: 0).rawValue
    }
    _ = reference
    r.record("compiles", true)
}

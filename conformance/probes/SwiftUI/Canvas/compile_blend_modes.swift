// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Canvas_compile_blend_modes(_ r: Recorder) {
    func isBitwise<T: BitwiseCopyable>(_: T.Type) {}
    func isEquatable<T: Equatable>(_: T.Type) {}
    func isRaw<T: RawRepresentable>(_: T.Type) {}
    func isSendable<T: Sendable>(_: T.Type) {}
    func isSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    let reference = {
        typealias Mode = GraphicsContext.BlendMode
        let _: [Mode] = [
            Mode.normal, Mode.darken, Mode.multiply, Mode.colorBurn, Mode.plusDarker, Mode.lighten, Mode.screen,
            Mode.colorDodge, Mode.plusLighter, Mode.overlay, Mode.softLight, Mode.hardLight, Mode.difference,
            Mode.exclusion, Mode.hue, Mode.saturation, Mode.color, Mode.luminosity, Mode.clear, Mode.copy,
            Mode.sourceIn, Mode.sourceOut, Mode.sourceAtop, Mode.destinationOver, Mode.destinationIn,
            Mode.destinationOut, Mode.destinationAtop, Mode.xor,
        ]
        let mode: Mode = Mode(rawValue: 0)
        let _ = mode.rawValue
        isBitwise(Mode.self)
        isEquatable(Mode.self)
        isRaw(Mode.self)
        isSendable(Mode.self)
        isSendableMetatype(Mode.self)
    }
    _ = reference
    r.record("compiles", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Canvas_compile_canvas(_ r: Recorder) {
    func isView<T: View>(_: T.Type) {}
    func isEquatable<T: Equatable>(_: T.Type) {}
    func isHashable<T: Hashable>(_: T.Type) {}
    func isSendable<T: Sendable>(_: T.Type) {}
    func isSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    let reference = {
        let _: Canvas<EmptyView> = Canvas(opaque: true, colorMode: .linear, rendersAsynchronously: true, renderer: { (context: inout GraphicsContext, size: CGSize) in })
        let _: Canvas<EmptyView> = Canvas { _, _ in }
        isView(Canvas<EmptyView>.self)
        let _: [ColorRenderingMode] = [.nonLinear, .linear, .extendedLinear]
        isEquatable(ColorRenderingMode.self)
        isHashable(ColorRenderingMode.self)
        isSendable(ColorRenderingMode.self)
        isSendableMetatype(ColorRenderingMode.self)
    }
    _ = reference
    r.record("compiles", true)
}

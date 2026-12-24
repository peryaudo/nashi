// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requiresAll<T: InsettableShape & View & Animatable & Sendable & SendableMetatype>(_: T.Type) {}

@MainActor
func probe_SwiftUI_ShapeKinds_compile_uneven_rounded_rectangle(_ r: Recorder) {
    let reference = {
        requiresAll(UnevenRoundedRectangle.self)
        let radii = RectangleCornerRadii(topLeading: 1, bottomLeading: 2, bottomTrailing: 3, topTrailing: 4)
        var shape = UnevenRoundedRectangle(cornerRadii: radii, style: .circular)
        let _ = UnevenRoundedRectangle(cornerRadii: radii)
        let _ = UnevenRoundedRectangle(topLeadingRadius: 1, bottomLeadingRadius: 2, bottomTrailingRadius: 3, topTrailingRadius: 4, style: .continuous)
        let _ = UnevenRoundedRectangle()
        shape.cornerRadii = radii
        shape.style = .continuous
        let _: RectangleCornerRadii = shape.cornerRadii
        let _: RoundedCornerStyle = shape.style
        let _: Path = shape.path(in: CGRect(x: 1, y: 2, width: 30, height: 20))
        let inset = shape.inset(by: 2)
        let _: Path = inset.path(in: CGRect(x: 1, y: 2, width: 30, height: 20))
    }
    _ = reference
    r.record("compiles", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requiresAll<T: Equatable & Animatable & BitwiseCopyable & Sendable & SendableMetatype>(_: T.Type) {}

@MainActor
func probe_SwiftUI_ShapeKinds_compile_rectangle_corner_radii(_ r: Recorder) {
    let reference = {
        requiresAll(RectangleCornerRadii.self)
        var radii = RectangleCornerRadii(topLeading: 1, bottomLeading: 2, bottomTrailing: 3, topTrailing: 4)
        let other = RectangleCornerRadii()
        radii.topLeading = 5
        radii.bottomLeading = 6
        radii.bottomTrailing = 7
        radii.topTrailing = 8
        let _: CGFloat = radii.topLeading + radii.bottomLeading + radii.bottomTrailing + radii.topTrailing
        let _: Bool = radii == other
    }
    _ = reference
    r.record("compiles", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requiresAll<T: InsettableShape & View & Animatable & Sendable & SendableMetatype>(_: T.Type) {}

@MainActor
func probe_SwiftUI_ShapeKinds_compile_capsule(_ r: Recorder) {
    let reference = {
        requiresAll(Capsule.self)
        var shape = Capsule(style: .circular)
        let _: RoundedCornerStyle = shape.style
        shape.style = .continuous
        let _ = Capsule()
        let _: Path = shape.path(in: CGRect(x: 1, y: 2, width: 30, height: 20))
        let inset = shape.inset(by: 2)
        let _: Path = inset.path(in: CGRect(x: 1, y: 2, width: 30, height: 20))
    }
    _ = reference
    r.record("compiles", true)
}

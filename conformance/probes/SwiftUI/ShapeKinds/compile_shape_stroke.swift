// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_compile_shape_stroke(_ r: Recorder) {
    let reference = {
        let _ = Circle().fill(style: FillStyle(eoFill: true))
        let _ = Circle().fill()
        let _ = Circle().stroke(Color.red, lineWidth: 2)
        let _ = Circle().stroke(Color.red)
        let stroked = Circle().stroke(style: StrokeStyle(lineWidth: 2))
        let _: Path = stroked.path(in: CGRect(x: 1, y: 2, width: 30, height: 20))
    }
    _ = reference
    r.record("compiles", true)
}

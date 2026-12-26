// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_PathBuilding_compile_path_building(_ r: Recorder) {
    let reference = {
        var path = Path()
        path.addLines([CGPoint.zero, CGPoint(x: 1, y: 1)])
        path.addCurve(to: .zero, control1: .zero, control2: .zero)
        path.addQuadCurve(to: .zero, control: .zero)
        path.addEllipse(in: .zero)
        path.addEllipse(in: .zero, transform: .identity)
        path.addRects([CGRect.zero])
        path.addRects([CGRect.zero], transform: .identity)
        path.addPath(Path())
        path.addPath(Path(), transform: .identity)
    }
    _ = reference
    r.record("compiles", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Shapes_compile_path_element(_ r: Recorder) {
    let reference = {
        let point = CGPoint(x: 2, y: 3)
        let _: [Path.Element] = [.move(to: point), .line(to: point),
            .quadCurve(to: point, control: point),
            .curve(to: point, control1: point, control2: point), .closeSubpath]
    }
    _ = reference
    r.record("compiles", true)
}

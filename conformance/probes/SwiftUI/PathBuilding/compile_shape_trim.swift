// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_PathBuilding_compile_shape_trim(_ r: Recorder) {
    let reference = {
        let shape = Rectangle()
        let _ = shape.trim()
        let _ = shape.trim(from: 0.25)
        let _ = shape.trim(to: 0.75)
        let _ = shape.trim(from: 0.25, to: 0.75)
    }
    _ = reference
    r.record("compiles", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_GlobalCoordinateSpace_coordinateSpace(_ r: Recorder) {
    let reference = {
        let _: CoordinateSpace = GlobalCoordinateSpace().coordinateSpace
    }
    _ = reference
    r.record("compiles", true)
}

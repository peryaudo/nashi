// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_LocalCoordinateSpace_init(_ r: Recorder) {
    let reference = {
        let _: LocalCoordinateSpace = LocalCoordinateSpace()
    }
    _ = reference
    r.record("compiles", true)
}

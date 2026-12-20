// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_type_LocalCoordinateSpace(_ r: Recorder) {
    let reference = {
        let _: LocalCoordinateSpace.Type = LocalCoordinateSpace.self
    }
    _ = reference
    r.record("compiles", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_CoordinateSpace_isGlobal(_ r: Recorder) {
    let reference = {
        let _: Bool = CoordinateSpace.global.isGlobal
    }
    _ = reference
    r.record("compiles", true)
}

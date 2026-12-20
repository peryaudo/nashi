// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_CoordinateSpace_isLocal(_ r: Recorder) {
    let reference = {
        let _: Bool = CoordinateSpace.local.isLocal
    }
    _ = reference
    r.record("compiles", true)
}

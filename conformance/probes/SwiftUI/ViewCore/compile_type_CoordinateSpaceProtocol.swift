// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_type_CoordinateSpaceProtocol(_ r: Recorder) {
    let reference = {
        let _: (any CoordinateSpaceProtocol).Type = (any CoordinateSpaceProtocol).self
    }
    _ = reference
    r.record("compiles", true)
}

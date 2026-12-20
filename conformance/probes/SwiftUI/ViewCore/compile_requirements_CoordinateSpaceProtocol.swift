// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_requirements_CoordinateSpaceProtocol(_ r: Recorder) {
    let reference = {
        func check<T: CoordinateSpaceProtocol>(_ value: T) -> CoordinateSpace { value.coordinateSpace }
        _ = check(GlobalCoordinateSpace())
    }
    _ = reference
    r.record("compiles", true)
}

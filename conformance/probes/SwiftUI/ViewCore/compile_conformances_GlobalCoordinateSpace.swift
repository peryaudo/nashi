// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_conformances_GlobalCoordinateSpace(_ r: Recorder) {
    let reference = {
        func check<T: CoordinateSpaceProtocol>(_: T.Type) {}
        check(GlobalCoordinateSpace.self)
    }
    _ = reference
    r.record("compiles", true)
}

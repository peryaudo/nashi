// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_conformances_CoordinateSpace(_ r: Recorder) {
    let reference = {
        func check<T: Hashable>(_: T.Type) {}
        check(CoordinateSpace.self)
    }
    _ = reference
    r.record("compiles", true)
}

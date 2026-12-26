// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_PathBuilding_compile_path_derived(_ r: Recorder) {
    let reference = {
        let path = Path()
        let _: Path = path.applying(.identity)
        let _: Path = path.offsetBy(dx: 1, dy: 2)
        let _: Path = path.strokedPath(StrokeStyle())
        let _: Path = path.trimmedPath(from: 0, to: 1)
    }
    _ = reference
    r.record("compiles", true)
}

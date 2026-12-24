// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_compile_path_ellipse(_ r: Recorder) {
    let reference = {
        let _: Path = Path(ellipseIn: CGRect(x: 1, y: 2, width: 30, height: 20))
    }
    _ = reference
    r.record("compiles", true)
}

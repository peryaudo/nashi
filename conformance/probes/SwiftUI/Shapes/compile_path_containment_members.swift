// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Shapes_compile_path_containment_members(_ r: Recorder) {
    let reference = {
        var p = Path()
        p.move(to: CGPoint(x: 1, y: 2))
        p.addLine(to: CGPoint(x: 3, y: 4))
        let _: Bool = p.contains(CGPoint(x: 1, y: 2))
        let _: Bool = p.contains(CGPoint(x: 1, y: 2), eoFill: true)
    }
    _ = reference
    r.record("compiles", true)
}

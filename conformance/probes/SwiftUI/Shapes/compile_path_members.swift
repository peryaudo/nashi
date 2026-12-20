// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Shapes_compile_path_members(_ r: Recorder) {
    let reference = {
        var p = Path()
        p.addRect(CGRect(x: 1, y: 2, width: 3, height: 4))
        p.addRoundedRect(in: CGRect(x: 1, y: 2, width: 30, height: 40), cornerSize: CGSize(width: 3, height: 4))
        let _: CGRect = p.boundingRect
        let _: CGPoint? = p.currentPoint
        let _: Bool = p.isEmpty
        p.forEach { (_: Path.Element) in }
        let _: Path? = Path(p.description)
    }
    _ = reference
    r.record("compiles", true)
}

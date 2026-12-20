// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Shapes_compile_rounded_rectangle_members(_ r: Recorder) {
    let reference = {
        var shape = RoundedRectangle(cornerSize: CGSize(width: 3, height: 4), style: .circular)
        shape.cornerSize = CGSize(width: 5, height: 6)
        shape.style = .continuous
        let _: CGSize = shape.cornerSize
        let _: RoundedCornerStyle = shape.style
    }
    _ = reference
    r.record("compiles", true)
}

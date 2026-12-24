// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_any_shape_style_members(_ r: Recorder) {
    let reference = {
        let _: AnyShapeStyle = AnyShapeStyle(Color.black)
        let gradient = LinearGradient(colors: [Color.black], startPoint: .top, endPoint: .bottom)
        let _: AnyShapeStyle = AnyShapeStyle(AnyShapeStyle(gradient))
    }
    _ = reference
    r.record("compiles", true)
}

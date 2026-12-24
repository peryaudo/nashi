// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_gradient_stop_members(_ r: Recorder) {
    let reference = {
        var stop = Gradient.Stop(color: Color.black, location: 0.5)
        stop.color = Color.white
        stop.location = 1
        let _: Color = stop.color
        let _: CGFloat = stop.location
    }
    _ = reference
    r.record("compiles", true)
}

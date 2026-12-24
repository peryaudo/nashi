// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_gradient_members(_ r: Recorder) {
    let reference = {
        var gradient = Gradient(colors: [Color.black, Color.white])
        gradient = Gradient(stops: [Gradient.Stop(color: Color.black, location: 0)])
        gradient.stops = gradient.stops
        let _: [Gradient.Stop] = gradient.stops
    }
    _ = reference
    r.record("compiles", true)
}

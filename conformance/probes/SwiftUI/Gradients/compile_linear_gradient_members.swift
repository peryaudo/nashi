// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_linear_gradient_members(_ r: Recorder) {
    let reference = {
        let gradient = Gradient(colors: [Color.black, Color.white])
        let stops = [Gradient.Stop(color: Color.black, location: 0)]
        let _: LinearGradient = LinearGradient(gradient: gradient, startPoint: .top, endPoint: .bottom)
        let _: LinearGradient = LinearGradient(colors: [Color.black], startPoint: .top, endPoint: .bottom)
        let _: LinearGradient = LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
        func style<S: ShapeStyle>(_ style: S) {}
        style(.linearGradient(colors: [Color.black], startPoint: .top, endPoint: .bottom))
        style(.linearGradient(stops: stops, startPoint: .top, endPoint: .bottom))
    }
    _ = reference
    r.record("compiles", true)
}

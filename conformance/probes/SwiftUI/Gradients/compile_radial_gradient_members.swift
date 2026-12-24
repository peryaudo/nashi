// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_radial_gradient_members(_ r: Recorder) {
    let reference = {
        let gradient = Gradient(colors: [Color.black, Color.white])
        let stops = [Gradient.Stop(color: Color.black, location: 0)]
        let _: RadialGradient = RadialGradient(gradient: gradient, center: .center, startRadius: 0, endRadius: 10)
        let _: RadialGradient = RadialGradient(colors: [Color.black], center: .center, startRadius: 0, endRadius: 10)
        let _: RadialGradient = RadialGradient(stops: stops, center: .center, startRadius: 0, endRadius: 10)
        func style<S: ShapeStyle>(_ style: S) {}
        style(.radialGradient(colors: [Color.black], center: .center, startRadius: 0, endRadius: 10))
        style(.radialGradient(stops: stops, center: .center, startRadius: 0, endRadius: 10))
    }
    _ = reference
    r.record("compiles", true)
}

// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_StringInterpolation_numeric_constraint(_ r: Recorder) {
    let typed = { (interpolation: inout LocalizedStringKey.StringInterpolation) in
        let integer: Int = 7
        let double: Double = 0.5
        let float: Float = 0.25
        interpolation.appendInterpolation(integer)
        interpolation.appendInterpolation(double)
        interpolation.appendInterpolation(float)
        interpolation.appendInterpolation(integer, specifier: "%lld")
        interpolation.appendInterpolation(double, specifier: "%.2f")
        interpolation.appendInterpolation(float, specifier: "%.2f")
    }
    _ = typed
    r.record("compiles", true)
}

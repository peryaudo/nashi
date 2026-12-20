// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_StringInterpolation_numeric_constraint(_ r: Recorder) {
    func reference<T: SwiftUI._FormatSpecifiable>(_ value: T, into interpolation: inout LocalizedStringKey.StringInterpolation) {
        interpolation.appendInterpolation(value)
    }
    let typed = { (interpolation: inout LocalizedStringKey.StringInterpolation) in
        reference(Int(7), into: &interpolation)
        reference(Double(0.5), into: &interpolation)
        reference(Float(0.25), into: &interpolation)
    }
    _ = typed
    r.record("compiles", true)
}

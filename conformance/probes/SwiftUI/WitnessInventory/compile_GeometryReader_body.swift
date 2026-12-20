// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_GeometryReader_body(_ r: Recorder) {
    func check<C: View>(_ type: GeometryReader<C>.Type) {
        let reference: @MainActor (GeometryReader<C>) -> GeometryReader<C>.Body = { $0.body }
        _ = reference
    }
    check(GeometryReader<Text>.self)
    r.record("compiles", true)
}

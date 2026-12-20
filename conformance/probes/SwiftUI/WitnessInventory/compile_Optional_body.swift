// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Optional_body(_ r: Recorder) {
    func check<W: View>(_ type: Optional<W>.Type) {
        let reference: @MainActor (Optional<W>) -> Optional<W>.Body = { $0.body }
        _ = reference
    }
    check(Optional<Text>.self)
    r.record("compiles", true)
}

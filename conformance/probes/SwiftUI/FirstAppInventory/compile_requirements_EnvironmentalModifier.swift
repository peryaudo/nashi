// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryModifier: ViewModifier {
    func body(content: Content) -> some View { content }
}
private struct InventoryEnvironmentalModifier: EnvironmentalModifier {
    nonisolated func resolve(in environment: EnvironmentValues) -> InventoryModifier { InventoryModifier() }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_requirements_EnvironmentalModifier(_ r: Recorder) {
    let compile = {
        func check<T: EnvironmentalModifier>(_ type: T.Type) { _ = T.ResolvedModifier.self }
        check(InventoryEnvironmentalModifier.self)
    }
    _ = compile
    r.record("compiles", true)
}

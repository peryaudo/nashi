// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_constraints_NavigationStack_View(_ r: Recorder) {
    func accepts<T>(_ type: T.Type) -> Bool { false }
    func accepts<T: View>(_ type: T.Type) -> Bool { true }

    func unconstrained<Data, Root: View>(_ data: Data.Type, _ root: Root.Type) -> Bool {
        accepts(NavigationStack<Data, Root>.self)
    }
    r.record("unconstrainedData", unconstrained(Int.self, Text.self))
    r.record("integerData", accepts(NavigationStack<Int, Text>.self))
    r.record("pathData", accepts(NavigationStack<NavigationPath, Text>.self))
}

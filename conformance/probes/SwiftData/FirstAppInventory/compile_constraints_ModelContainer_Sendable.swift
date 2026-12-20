// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_constraints_ModelContainer_Sendable(_ r: Recorder) {
    func accepts<T>(_ type: T.Type) -> Bool { false }
    func accepts<T: Sendable>(_ type: T.Type) -> Bool { true }

    r.record("sendable", accepts(ModelContainer.self))
}

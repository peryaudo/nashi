// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_type_ModelActor(_ r: Recorder) {
    _ = (any SwiftData.ModelActor).self
    func acceptsActor<A: Actor>(_ value: A) {}
    func acceptsModelActor<A: SwiftData.ModelActor>(_ value: A) {
        acceptsActor(value)
    }
    r.record("compiles", true)
}

// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@ModelActor
private actor SharedContainerActor {}

private func makeActor(_ container: ModelContainer) -> SharedContainerActor {
    let actor = SharedContainerActor(modelContainer: container)
    _ = container.configurations
    return actor
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ModelActor_shared_container(_ r: Recorder) {
    _ = makeActor
    r.record("compiles", true)
}

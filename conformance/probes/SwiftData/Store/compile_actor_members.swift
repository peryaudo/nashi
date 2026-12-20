// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@Model
private final class ActorRow {
    var number: Int = 0
    init() {}
}

@ModelActor
private actor Worker {
    func check(_ id: PersistentIdentifier) {
        let _: ActorRow? = self[id, as: ActorRow.self]
        _ = modelExecutor
        _ = unownedExecutor
    }
}

private func enqueue(_ executor: DefaultSerialModelExecutor, _ job: consuming ExecutorJob) {
    executor.enqueue(job)
}

@MainActor
func probe_SwiftData_Store_compile_actor_members(_ r: Recorder) {
    let reference: (ModelContainer) -> Worker = { Worker(modelContainer: $0) }
    _ = reference
    r.record("compiles", true)
}

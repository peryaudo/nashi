// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    var label: String
    init(_ number: Int, _ label: String) {
        self.number = number
        self.label = label
    }
}

@ModelActor
private actor StoreWorker {
    func exercise() throws -> [Bool] {
        let current = modelContext
        let result = [current === modelContext, current === modelExecutor.modelContext, current.autosaveEnabled]
        current.insert(Row(7, "actor"))
        try current.save()
        return result
    }
}

@MainActor
func probe_SwiftData_Store_actor_context(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("actor_context", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let actor = StoreWorker(modelContainer: container)
        r.record("container", actor.modelContainer === container)
        r.record("executor", actor.modelExecutor is DefaultSerialModelExecutor)
        var result: [Bool]?
        var failure: String?
        let task = Task { @MainActor in
            do { result = try await actor.exercise() }
            catch { failure = String(describing: type(of: error)) }
        }
        guard ProbeRunLoop.run(until: { result != nil || failure != nil }) else {
            task.cancel()
            r.record("timeout", true)
            return
        }
        r.record("actorState", result)
        r.record("actorError", failure)
        r.record("mainValues", try container.mainContext.fetch(FetchDescriptor<Row>()).map { $0.label })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}

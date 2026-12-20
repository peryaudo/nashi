// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var label: String
    init(_ label: String) { self.label = label }
}

@Model
private final class Other {
    var label: String
    init(_ label: String) { self.label = label }
}

private struct LookupResult: Sendable {
    var present: Bool
    var attached: Bool
    var identifierMatches: Bool
    var sameHeld: Bool
    var value: String?
}

@ModelActor
private actor Worker {
    private var held: Row?

    func remember(_ identifier: PersistentIdentifier) -> Bool {
        held = self[identifier, as: Row.self]
        return held != nil
    }

    func lookup(_ identifier: PersistentIdentifier) -> LookupResult {
        guard let row = self[identifier, as: Row.self] else {
            return LookupResult(present: false, attached: false, identifierMatches: false, sameHeld: false, value: nil)
        }
        return LookupResult(present: true, attached: row.modelContext === modelContext,
                           identifierMatches: row.persistentModelID == identifier,
                           sameHeld: row === held, value: row.label)
    }
}

@MainActor
func probe_SwiftData_Store_actor_subscript_deleted_held_value(_ r: Recorder) {
    do {
        let schema = Schema([Row.self, Other.self])
        let config = ModelConfiguration("actor_subscript_deleted_held_value", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let row = Row("original")
        context.insert(row)
        try context.save()
        let identifier = row.persistentModelID
        let worker = Worker(modelContainer: container)
        var remembered: Bool?
        var observation: LookupResult?
        var failure: String?
        let task = Task { @MainActor in
            do {
                remembered = await worker.remember(identifier)
                context.delete(row)
                try context.save()
                observation = await worker.lookup(identifier)
            } catch {
                failure = String(describing: type(of: error))
            }
        }
        guard ProbeRunLoop.run(until: { observation != nil || failure != nil }) else {
            task.cancel()
            r.record("timeout", true)
            return
        }
        r.record("remembered", remembered)
        r.record("error", failure)
        if let result = observation {
            r.record("present", result.present)
            r.record("attached", result.attached)
            r.record("identifierMatches", result.identifierMatches)
            r.record("sameHeld", result.sameHeld)
            r.record("value", result.value)
        }
    } catch {
        r.record("setupError", String(describing: type(of: error)))
    }
}

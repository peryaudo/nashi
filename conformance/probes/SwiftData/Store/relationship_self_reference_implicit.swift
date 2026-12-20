// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Node {
    var code: Int
    var next: Node?
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_relationship_self_reference_implicit(_ r: Recorder) {
    do {
        let schema = Schema([Node.self])
        let config = ModelConfiguration("relationship_self_reference_implicit", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        r.record("inverseName", schema.entity(for: Node.self)?.relationshipsByName["next"]?.inverseName)
        let first = Node(1)
        let second = Node(2)
        let third = Node(3)
        let nodes = [first, second, third]
        func observe(_ phase: String) {
            r.record(phase + ".next", nodes.map { $0.next?.code })
            r.record(phase + ".attached", nodes.map { $0.modelContext === context })
        }
        first.next = second
        observe("firstLink")
        second.next = third
        observe("secondLink")
        context.insert(first)
        observe("inserted")
        try context.save()
        observe("saved")
        let reader = ModelContext(container)
        let rows = try reader.fetch(FetchDescriptor<Node>(sortBy: [SortDescriptor(\Node.code)]))
        r.record("storedCodes", rows.map { $0.code })
        r.record("storedNext", rows.map { $0.next?.code })
        r.record("storedSelfLinks", rows.map { $0.next === $0 })
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}

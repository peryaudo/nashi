// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var code: Int
    @Relationship(inverse: \Child.parent) var children: [Child] = []
    init(_ code: Int) { self.code = code }
}

@Model
private final class Child {
    var code: Int
    var parent: Parent
    init(_ code: Int, parent: Parent) {
        self.code = code
        self.parent = parent
    }
}

@MainActor
func probe_SwiftData_Store_context_required_remove_after_remote_move(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("context_required_remove_after_remote_move", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let local = ModelContext(container)
        let remote = ModelContext(container)
        local.autosaveEnabled = false
        remote.autosaveEnabled = false
        let source = Parent(1)
        let destination = Parent(2)
        let removed = Child(10, parent: source)
        let retained = Child(20, parent: source)
        local.insert(removed)
        local.insert(retained)
        local.insert(destination)
        try local.save()
        let removedID = removed.persistentModelID
        let retainedID = retained.persistentModelID
        let descriptor = FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.code)])
        let remoteParents = try remote.fetch(descriptor)
        guard let remoteSource = remoteParents.first(where: { $0.code == 1 }),
              let remoteDestination = remoteParents.first(where: { $0.code == 2 }),
              let remoteChild = remoteSource.children.first(where: { $0.persistentModelID == removedID }) else {
            r.record("initialMissing", true)
            return
        }
        func membership(_ parent: Parent) -> [Bool] {
            [removedID, retainedID].map { id in parent.children.contains { $0.persistentModelID == id } }
        }
        func observe(_ phase: String) {
            r.record(phase + ".localMembership", [source, destination].map { membership($0) })
            r.record(phase + ".remoteMembership", [remoteSource, remoteDestination].map { membership($0) })
            r.record(phase + ".changes", [local.hasChanges, remote.hasChanges, source.hasChanges, removed.hasChanges, remoteSource.hasChanges, remoteChild.hasChanges])
            r.record(phase + ".localArrays", [local.insertedModelsArray.count, local.changedModelsArray.count, local.deletedModelsArray.count])
            r.record(phase + ".remoteArrays", [remote.insertedModelsArray.count, remote.changedModelsArray.count, remote.deletedModelsArray.count])
        }
        func save(_ context: ModelContext, _ phase: String) {
            do {
                try context.save()
                r.record(phase + ".saved", true)
            } catch {
                let nsError = error as NSError
                r.record(phase + ".errorType", String(describing: type(of: error)))
                r.record(phase + ".errorDomain", nsError.domain)
                r.record(phase + ".errorCode", nsError.code)
                r.record(phase + ".validation", (error as? SwiftDataError) == .modelValidationFailure)
            }
        }
        observe("initial")
        source.children.removeAll { $0 === removed }
        remoteChild.parent = remoteDestination
        observe("pending")
        save(remote, "remoteSave")
        observe("afterRemoteSave")
        save(local, "localSave")
        observe("afterLocalSave")
        let reader = ModelContext(container)
        let parents = try reader.fetch(descriptor)
        r.record("storedParentCodes", parents.map { $0.code })
        r.record("storedMembership", parents.map { membership($0) })
        let children = try reader.fetch(FetchDescriptor<Child>(sortBy: [SortDescriptor(\Child.code)]))
        r.record("storedChildCodes", children.map { $0.code })
        r.record("storedChildParents", children.map { $0.parent.code })
    } catch {
        let nsError = error as NSError
        r.record("setupOrFetchErrorType", String(describing: type(of: error)))
        r.record("setupOrFetchErrorDomain", nsError.domain)
        r.record("setupOrFetchErrorCode", nsError.code)
    }
}

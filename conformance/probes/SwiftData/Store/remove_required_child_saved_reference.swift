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
func probe_SwiftData_Store_remove_required_child_saved_reference(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("remove_required_child_saved_reference", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Parent(1)
        let removed = Child(10, parent: parent)
        let kept = Child(20, parent: parent)
        context.insert(removed)
        context.insert(kept)
        try context.save()
        parent.children.removeAll { $0 === removed }
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            let nsError = error as NSError
            r.record("saveErrorDomain", nsError.domain)
            r.record("saveErrorCode", nsError.code)
        }
        r.record("members", parent.children.map { $0.code }.sorted())
        r.record("changes", [context.hasChanges, parent.hasChanges, removed.hasChanges, kept.hasChanges])
        r.record("keptReference", kept.parent === parent)
        r.record("removedReference", removed.parent === parent)
        r.record("removedParentCode", removed.parent.code)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var name: String
    @Relationship(inverse: \Child.parent) var children: [Child]?
    init(_ name: String, children: [Child]?) {
        self.name = name
        self.children = children
    }
}

@Model
private final class Child {
    var parent: Parent?
    var code: Int
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_relationship_optional_many_nil(_ r: Recorder) {
    do {
        let schema = Schema([Parent.self, Child.self])
        let config = ModelConfiguration("relationship_optional_many_nil", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let parent = Parent("nil", children: nil)
        let control = Parent("empty", children: [])
        func observe(_ phase: String, _ model: Parent) {
            r.record(phase + ".nil", model.children == nil)
            r.record(phase + ".count", model.children?.count)
        }
        observe("beforeNil", parent)
        observe("beforeEmpty", control)
        context.insert(parent)
        context.insert(control)
        observe("insertedNil", parent)
        observe("insertedEmpty", control)
        try context.save()
        observe("savedNil", parent)
        observe("savedEmpty", control)
        let descriptor = FetchDescriptor<Parent>(sortBy: [SortDescriptor(\Parent.name)])
        let fetched = try context.fetch(descriptor)
        for model in fetched { observe("refetched." + model.name, model) }
        r.record("originalIdentity", fetched.map { [$0 === parent, $0 === control] })
        let reader = ModelContext(container)
        for model in try reader.fetch(descriptor) { observe("reader." + model.name, model) }
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}

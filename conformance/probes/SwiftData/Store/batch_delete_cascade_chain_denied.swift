// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Root {
    var code: Int
    @Relationship(deleteRule: .cascade, inverse: \Middle.root) var middles: [Middle] = []
    init(_ code: Int) { self.code = code }
}

@Model
private final class Middle {
    var code: Int
    var root: Root?
    @Relationship(deleteRule: .deny, inverse: \Leaf.middle) var leaves: [Leaf] = []
    init(_ code: Int) { self.code = code }
}

@Model
private final class Leaf {
    var code: Int
    var middle: Middle?
    init(_ code: Int) { self.code = code }
}

@MainActor
private func makeContext(_ name: String, _ types: [any PersistentModel.Type]) throws -> (ModelContainer, ModelContext) {
    let schema = Schema(types)
    let config = ModelConfiguration(name, schema: schema, isStoredInMemoryOnly: true)
    let container = try ModelContainer(for: schema, configurations: [config])
    let context = ModelContext(container)
    context.autosaveEnabled = false
    return (container, context)
}

@MainActor
private func attempt(_ r: Recorder, _ key: String, _ body: () throws -> Void) {
    do {
        try body()
        r.record(key + ".threw", false)
    } catch {
        let nsError = error as NSError
        r.record(key + ".threw", true)
        r.record(key + ".errorType", String(describing: type(of: error)))
        r.record(key + ".errorDomain", nsError.domain)
        r.record(key + ".errorCode", nsError.code)
    }
}

@MainActor
func probe_SwiftData_Store_batch_delete_cascade_chain_denied(_ r: Recorder) {
    for batch in [true, false] {
        let key = batch ? "batch" : "single"
        do {
            let (container, context) = try makeContext("batch_delete_cascade_chain_denied_" + key, [Root.self, Middle.self, Leaf.self])
            let roots = [Root(1), Root(2)]
            let middles = [Middle(1), Middle(2)]
            for root in roots { context.insert(root) }
            for middle in middles { context.insert(middle) }
            middles[0].root = roots[0]
            middles[1].root = roots[1]
            let leaves = [Leaf(1), Leaf(2), Leaf(3)]
            for leaf in leaves { context.insert(leaf) }
            leaves[0].middle = middles[0]
            leaves[1].middle = middles[0]
            leaves[2].middle = middles[1]
            try context.save()
            attempt(r, key + ".call") {
                let predicate = #Predicate<Root> { $0.code == 1 }
                if batch {
                    try context.delete(model: Root.self, where: predicate)
                } else {
                    for match in try context.fetch(FetchDescriptor(predicate: predicate)) { context.delete(match) }
                }
            }
            r.record(key + ".called.hasChanges", context.hasChanges)
            attempt(r, key + ".save") { try context.save() }
            let reader = ModelContext(container)
            let storedRoots = try reader.fetch(FetchDescriptor<Root>(sortBy: [SortDescriptor(\Root.code)]))
            let storedMiddles = try reader.fetch(FetchDescriptor<Middle>(sortBy: [SortDescriptor(\Middle.code)]))
            let storedLeaves = try reader.fetch(FetchDescriptor<Leaf>(sortBy: [SortDescriptor(\Leaf.code)]))
            r.record(key + ".stored.roots", storedRoots.map { $0.code })
            r.record(key + ".stored.middles", storedMiddles.map { $0.code })
            r.record(key + ".stored.leaves", storedLeaves.map { $0.code })
            r.record(key + ".stored.middleLinked", storedMiddles.map { $0.root != nil })
            r.record(key + ".stored.leafLinked", storedLeaves.map { $0.middle != nil })
        } catch {
            r.record(key + ".setupOrFetchError", String(describing: type(of: error)))
        }
    }
}

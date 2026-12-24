// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData

@Model final class Holder {
    var name: String
    @Relationship(deleteRule: .noAction, inverse: \Held.holder) var held: [Held] = []
    init(_ name: String) { self.name = name }
}

@Model final class Held {
    var code: Int
    var holder: Holder
    init(_ code: Int, holder: Holder) {
        self.code = code
        self.holder = holder
    }
}

@Model final class Unrelated {
    var code: Int
    init(_ code: Int) { self.code = code }
}

@main struct NoActionApp {
    static func main() throws {
        for inMemory in [true, false] {
            let schema = Schema([Holder.self, Held.self, Unrelated.self])
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
            let container = try ModelContainer(for: schema, configurations: [configuration])
            let context = ModelContext(container)
            context.autosaveEnabled = false
            context.insert(Held(1, holder: Holder("holder")))
            try context.save()
            try context.delete(model: Holder.self)

            // The link noAction left behind must not stop later saves.
            context.insert(Unrelated(2))
            try context.save()
            let other = ModelContext(container)
            other.insert(Unrelated(3))
            try other.save()
            let child = try other.fetch(FetchDescriptor<Held>())[0]
            child.code = 4
            try other.save()
            let reader = ModelContext(container)
            let codes = try reader.fetch(FetchDescriptor<Held>()).map(\.code)
            let holders = try reader.fetchCount(FetchDescriptor<Holder>())
            let unrelated = try reader.fetchCount(FetchDescriptor<Unrelated>())
            precondition(codes == [4] && holders == 0 && unrelated == 2)

            reader.delete(try reader.fetch(FetchDescriptor<Held>())[0])
            try reader.save()
            let left = try ModelContext(container).fetchCount(FetchDescriptor<Held>())
            precondition(left == 0)
        }
    }
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI

// Each record is one line of the launch log (oracle/README.md, "Standalone app launch log").
func record(_ text: String) {
    print("NASHI_LAUNCH: " + text)
    fflush(nil)
}

@Model final class Item {
    var name: String
    var rank: Int
    var done: Bool
    init(_ name: String, rank: Int, done: Bool = false) {
        self.name = name
        self.rank = rank
        self.done = done
    }
}

@Model final class Tag {
    var title: String
    init(_ title: String) { self.title = title }
}

enum NotesSchema: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(2, 1, 0) }
    static var models: [any PersistentModel.Type] { [Note.self, Folder.self] }

    @Model final class Note {
        var text: String
        init(_ text: String) { self.text = text }
    }

    @Model final class Folder {
        var title: String
        init(_ title: String) { self.title = title }
    }
}

/// What the views hold now; a body writes its results here and the steps read them.
@MainActor enum Board {
    static var lines: [String: String] = [:]
    static var setups = 0
    static var innerContext: ModelContext?
    static var ready: ModelContainer?

    static func report(_ step: String) {
        for key in lines.keys.sorted() { record("\(step) \(key)=\(lines[key]!)") }
    }
}

@ModelActor actor Writer {
    func insert(_ name: String, rank: Int) throws {
        modelContext.insert(Item(name, rank: rank, done: true))
        try modelContext.save()
    }

    func rename(_ old: String, to new: String) throws {
        for item in try modelContext.fetch(FetchDescriptor<Item>()) where item.name == old { item.name = new }
        try modelContext.save()
    }

    func delete(_ name: String) throws {
        for item in try modelContext.fetch(FetchDescriptor<Item>()) where item.name == name { modelContext.delete(item) }
        try modelContext.save()
    }
}

@MainActor func pause() async {
    await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { continuation.resume() }
    }
}

struct InnerView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Tag.title, order: .reverse) private var tags: [Tag]
    let outer: ModelContext

    var body: some View {
        Board.lines["inner"] = "\(tags.map(\.title)) own=\(context.container !== outer.container)"
            + " main=\(context === context.container.mainContext) autosave=\(context.autosaveEnabled)"
        return Color.clear.onAppear { Board.innerContext = context }
    }
}

struct NotesView: View {
    @Query(animation: .default) private var notes: [NotesSchema.Note]
    @Environment(\.modelContext) private var context

    var body: some View {
        Board.lines["notes"] = "\(notes.map(\.text)) version=\(context.container.schema.version)"
            + " entities=\(context.container.schema.entities.map(\.name).sorted())"
        return Color.clear
    }
}

struct GivenContextView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Item.name) private var items: [Item]
    let expected: ModelContext

    var body: some View {
        Board.lines["given"] = "same=\(context === expected) \(items.map(\.name))"
        return Color.clear
    }
}

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Item.name) private var all: [Item]
    @Query(filter: #Predicate<Item> { $0.done }, sort: \Item.name, order: .reverse, animation: .default)
    private var done: [Item]
    @Query(sort: [SortDescriptor(\Item.rank, order: .reverse)], transaction: nil) private var ranked: [Item]
    @Query(filter: #Predicate<Item> { $0.rank > 1 }, sort: [SortDescriptor(\Item.rank)], animation: .default)
    private var high: [Item]
    @Query(FetchDescriptor<Item>(sortBy: [SortDescriptor(\Item.rank)]), animation: .default)
    private var described: [Item]
    @Query(animation: .default) private var tags: [Tag]
    @State private var notes = try! ModelContainer(
        for: Schema(versionedSchema: NotesSchema.self),
        configurations: [ModelConfiguration(schema: Schema(versionedSchema: NotesSchema.self), isStoredInMemoryOnly: true)])
    @State private var given: ModelContext?
    @State private var round = 0

    var body: some View {
        Board.lines["all"] = "\(all.map { "\($0.name):\($0.rank):\($0.done)" })"
        Board.lines["done"] = "\(done.map(\.name))"
        Board.lines["ranked"] = "\(ranked.map(\.name))"
        Board.lines["high"] = "\(high.map(\.name))"
        Board.lines["described"] = "\(described.map(\.name))"
        Board.lines["tags"] = "\(tags.map(\.title).sorted())"
        return VStack {
            Text("round \(round)")
            InnerView(outer: context)
                .modelContainer(for: Tag.self, inMemory: true, isAutosaveEnabled: false) { result in
                    if case .success(let container) = result {
                        Board.setups += 1
                        container.mainContext.insert(Tag("inner"))
                    }
                }
            NotesView().modelContainer(notes)
            if let given { GivenContextView(expected: given).modelContext(given) }
        }
        .onAppear { Task { await steps() } }
    }

    private func steps() async {
        record("appear main=\(context === context.container.mainContext) autosave=\(context.autosaveEnabled)")
        record("appear ready=\(context === Board.ready!.mainContext)")
        record("appear entities=\(context.container.schema.entities.map(\.name).sorted())")
        await pause()
        Board.report("start")

        context.insert(Item("delta", rank: 4, done: true))
        await pause()
        Board.report("insert")

        context.delete(all.first { $0.name == "alpha" }!)
        await pause()
        Board.report("delete")

        all.first { $0.name == "bravo" }!.done = true
        round += 1
        await pause()
        Board.report("change")

        try! context.save()
        let writer = Writer(modelContainer: context.container)
        try! await writer.insert("echo", rank: 0)
        record("actor insert returned=\(Board.lines["all"]!)")
        await pause()
        Board.report("actor-insert")

        try! await writer.rename("charlie", to: "zulu")
        await pause()
        Board.report("actor-rename")

        try! await writer.delete("delta")
        await pause()
        Board.report("actor-delete")

        given = ModelContext(context.container)
        notes.mainContext.insert(NotesSchema.Note("first"))
        Board.innerContext!.insert(Tag("more"))
        await pause()
        Board.report("others")
        record("setups=\(Board.setups)")
        print("NASHI_LAUNCH_ACTIVE")
        fflush(nil)
    }
}

// The inner of the two scene modifiers, with a ready container, decides what the window reads.
@main struct ContainersApp: App {
    private let container: ModelContainer

    init() {
        container = try! ModelContainer(
            for: Item.self, Tag.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        for item in [Item("charlie", rank: 3), Item("alpha", rank: 1, done: true), Item("bravo", rank: 2)] {
            container.mainContext.insert(item)
        }
        container.mainContext.insert(Tag("seed"))
        Board.ready = container
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(container)
        .modelContainer(for: [Item.self, Tag.self], inMemory: true) { result in
            switch result {
            case .success(let outer):
                record("scene setup autosave=\(outer.mainContext.autosaveEnabled) ready=\(outer === Board.ready)")
            case .failure:
                record("scene setup failed")
            }
        }
    }
}

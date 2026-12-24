// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import UIKit
import ProbeKit

@Model
private final class Scroll {
    var rank: Int = 0
    init() {}
}

@Model
private final class Seal {
    var number: Int = 0
    init() {}
}

@MainActor
private final class Log {
    var events: [String] = []
    var context: ModelContext?
    var delivered: ModelContainer?
    var setups = 0
}

private struct Child: View {
    @Environment(\.modelContext) private var context
    let log: Log

    init(log: Log) { self.log = log }

    var body: some View {
        log.events.append("body")
        log.context = context
        return Color.clear.onAppear { log.events.append("appear") }
    }
}

@MainActor
private func facts(_ prefix: String, _ log: Log, _ r: Recorder) {
    guard let context = log.context else {
        r.record(prefix + "hasContext", false)
        return
    }
    let container = context.container
    r.record(prefix + "isMainContext", context === container.mainContext)
    r.record(prefix + "autosave", context.autosaveEnabled)
    r.record(prefix + "mainAutosave", container.mainContext.autosaveEnabled)
    r.record(prefix + "entities", container.schema.entities.map { $0.name }.sorted())
    r.record(prefix + "configurations", container.configurations.count)
    r.record(prefix + "inMemory", container.configurations.map { $0.isStoredInMemoryOnly })
    r.record(prefix + "deliveredIsEnvironment", log.delivered === container)
}

@MainActor
private func mount<V: View>(_ root: V, _ body: (UIHostingController<V>, () -> Void) -> Void) {
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    func settle() {
        ProbeRunLoop.run(for: 0.04)
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.04)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    settle()
    body(host, settle)
}

private func matchingConstants(_ error: any Error) -> [String] {
    let candidates: [(String, SwiftDataError)] = [
        ("unsupportedKeyPath", .unsupportedKeyPath),
        ("configurationFileNameContainsInvalidCharacters", .configurationFileNameContainsInvalidCharacters),
        ("configurationFileNameTooLong", .configurationFileNameTooLong),
        ("configurationSchemaNotFoundInContainerSchema", .configurationSchemaNotFoundInContainerSchema),
        ("duplicateConfiguration", .duplicateConfiguration),
        ("loadIssueModelContainer", .loadIssueModelContainer),
        ("modelValidationFailure", .modelValidationFailure),
        ("backwardMigration", .backwardMigration),
        ("unknownSchema", .unknownSchema)
    ]
    return candidates.filter { $0.1 == (error as? SwiftDataError) }.map { $0.0 }
}

// Moves the files of the default store aside and puts them back afterwards, so no other probe sees what this one writes.
@MainActor
private func withEmptyDefaultStore(_ url: URL, _ body: () throws -> Void) throws {
    let manager = FileManager.default
    let paths = ["", "-wal", "-shm"].map { url.path + $0 }
    for path in paths where manager.fileExists(atPath: path) {
        try manager.moveItem(atPath: path, toPath: path + ".aside")
    }
    defer {
        for path in paths {
            try? manager.removeItem(atPath: path)
            try? manager.moveItem(atPath: path + ".aside", toPath: path)
        }
    }
    try manager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try body()
}

private struct Root: View {
    let log: Log
    let outcome: (Result<ModelContainer, any Error>) -> Void

    var body: some View {
        Child(log: log).modelContainer(for: [Scroll.self, Seal.self], onSetup: outcome)
    }
}

@MainActor
func probe_SwiftData_ContainersAndQueries_moth_eaten_archive_will_not_open(_ r: Recorder) {
    let url = ModelConfiguration(schema: Schema([Scroll.self]), isStoredInMemoryOnly: false).url
    do {
        try withEmptyDefaultStore(url) {
            try Data(repeating: 63, count: 4096).write(to: url)
            let log = Log()
            var errors: [[String]] = []
            var successes = 0
            let root = Root(log: log) { result in
                log.setups += 1
                switch result {
                case .success(let container):
                    successes += 1
                    log.delivered = container
                case .failure(let error):
                    errors.append([String(describing: type(of: error))] + matchingConstants(error))
                }
            }
            mount(root) { _, _ in
                r.record("setups", log.setups)
                r.record("successes", successes)
                r.record("errors", errors)
                facts("environment_", log, r)
            }
        }
    } catch {
        r.record("probeError", true)
    }
}

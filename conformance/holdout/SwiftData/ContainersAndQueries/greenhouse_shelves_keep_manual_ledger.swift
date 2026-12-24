// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import UIKit
import ProbeKit

@Model
private final class Fern {
    var rank: Int = 0
    init() {}
}

@Model
private final class Moss {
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

private struct Root: View {
    let log: Log

    var body: some View {
        log.events.append("root")
        return Child(log: log).modelContainer(for: [Fern.self, Moss.self], inMemory: true, isAutosaveEnabled: false, onSetup: { result in
            log.setups += 1
            log.events.append("setup")
            if case .success(let container) = result { log.delivered = container }
        })
    }
}

@MainActor
func probe_SwiftData_ContainersAndQueries_greenhouse_shelves_keep_manual_ledger(_ r: Recorder) {
    let log = Log()
    mount(Root(log: log)) { _, _ in
        facts("", log, r)
        r.record("setups", log.setups)
    }
}

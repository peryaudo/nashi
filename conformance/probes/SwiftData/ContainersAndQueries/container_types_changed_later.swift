// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import UIKit
import ProbeKit

@Model
private final class Row {
    var rank: Int = 0
    init() {}
}

@Model
private final class Extra {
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
    let types: [any PersistentModel.Type]

    var body: some View {
        Child(log: log).modelContainer(for: types, inMemory: true, onSetup: { result in
            log.setups += 1
            if case .success(let container) = result { log.delivered = container }
        })
    }
}

@MainActor
func probe_SwiftData_ContainersAndQueries_container_types_changed_later(_ r: Recorder) {
    let log = Log()
    mount(Root(log: log, types: [Row.self])) { host, settle in
        let first = log.context?.container
        facts("before_", log, r)
        r.record("before_setups", log.setups)
        host.rootView = Root(log: log, types: [Row.self, Extra.self])
        settle()
        r.record("sameContainer", log.context?.container === first)
        facts("after_", log, r)
        r.record("after_setups", log.setups)
    }
}

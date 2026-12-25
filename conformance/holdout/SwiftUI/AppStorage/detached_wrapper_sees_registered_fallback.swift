// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

private func show(_ value: Data?) -> String { value.map { "data \(Array($0))" } ?? "nil" }
private func show(_ value: Date?) -> String { value.map { "date \($0.timeIntervalSinceReferenceDate)" } ?? "nil" }
private func show(_ value: URL?) -> String { value.map { "url \($0.absoluteString)" } ?? "nil" }
private func show<T>(_ value: T?) -> String { value.map { "\($0)" } ?? "nil" }

private enum Mode: String { case off, low, high }
private enum Level: Int { case one = 1, two, three }


private struct Owner {
    @AppStorage var level: Level
    @AppStorage var other: Level?
    init(_ store: UserDefaults) {
        _level = AppStorage(wrappedValue: .one, "nashi.as.detached.level", store: store)
        _other = AppStorage("nashi.as.detached.level", store: store)
    }
}

@MainActor
func probe_SwiftUI_AppStorage_detached_wrapper_sees_registered_fallback(_ r: Recorder) {
    let store = UserDefaults(suiteName: "nashi.appstorage.detached_wrapper_sees_registered_fallback")!
    store.removePersistentDomain(forName: "nashi.appstorage.detached_wrapper_sees_registered_fallback")
    let registration = store.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        store.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        store.register(defaults: registration)
        store.removePersistentDomain(forName: "nashi.appstorage.detached_wrapper_sees_registered_fallback")
    }
    let owner = Owner(store)
    r.record("absent", [show(owner.level), show(owner.other)])
    store.register(defaults: ["nashi.as.detached.level": 3])
    r.record("registered", [show(owner.level), show(owner.other)])
    owner.level = .two
    r.record("written", [show(owner.level), show(owner.other), show(store.object(forKey: "nashi.as.detached.level"))])
    owner.other = nil
    r.record("erased", [show(owner.level), show(owner.other), show(store.object(forKey: "nashi.as.detached.level"))])
}

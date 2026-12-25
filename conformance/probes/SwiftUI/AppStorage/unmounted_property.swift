// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

private func show(_ value: Data?) -> String { value.map { "data \(Array($0))" } ?? "nil" }
private func show(_ value: Date?) -> String { value.map { "date \($0.timeIntervalSinceReferenceDate)" } ?? "nil" }
private func show(_ value: URL?) -> String { value.map { "url \($0.absoluteString)" } ?? "nil" }
private func show<T>(_ value: T?) -> String { value.map { "\($0)" } ?? "nil" }


@MainActor
func probe_SwiftUI_AppStorage_unmounted_property(_ r: Recorder) {
    let store = UserDefaults(suiteName: "nashi.appstorage.unmounted_property")!
    store.removePersistentDomain(forName: "nashi.appstorage.unmounted_property")
    let standardKey = "nashi.appstorage.unmounted.standard"
    defer {
        store.removePersistentDomain(forName: "nashi.appstorage.unmounted_property")
        UserDefaults.standard.removeObject(forKey: standardKey)
    }
    store.set(4, forKey: "count")
    let count = AppStorage(wrappedValue: 1, "count", store: store)
    let binding = count.projectedValue
    r.record("presetRead", count.wrappedValue)
    store.set(9, forKey: "count")
    r.record("laterRead", count.wrappedValue)
    count.wrappedValue = 12
    r.record("written", [count.wrappedValue, binding.wrappedValue, store.integer(forKey: "count")])
    binding.wrappedValue = 15
    r.record("boundWritten", [count.wrappedValue, binding.wrappedValue, store.integer(forKey: "count")])
    let name = AppStorage<String?>("name", store: store)
    r.record("optionalRead", show(name.wrappedValue))
    name.wrappedValue = "detached"
    r.record("optionalWritten", [show(name.wrappedValue), show(store.string(forKey: "name"))])
    let plain = AppStorage(wrappedValue: 2, standardKey)
    r.record("standardRead", plain.wrappedValue)
    plain.wrappedValue = 3
    r.record("standardStored", show(UserDefaults.standard.object(forKey: standardKey)))
}

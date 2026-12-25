// SPDX-License-Identifier: Apache-2.0

// Whether two objects write to one domain. SwiftUI calls this Nashi-owned Swift ABI bridge.
@_silgen_name("_NashiUserDefaultsWritesSameSuite")
@usableFromInline
internal func nashiWritesSameSuite(_ first: UserDefaults, _ second: UserDefaults) -> Bool {
    first.writeDomain == second.writeDomain
}

private let keyChanges = NotificationCenter()

// For AppStorage, where Apple's observes a key of the store: a set, removal or registration through any object of a suite.
@_silgen_name("_NashiUserDefaultsKeyChanges")
@usableFromInline
internal func nashiKeyChanges() -> NotificationCenter { keyChanges }

internal func nashiPostKeyChange(_ store: UserDefaults, _ key: String) {
    keyChanges.post(name: NSNotification.Name(rawValue: key), object: store)
}

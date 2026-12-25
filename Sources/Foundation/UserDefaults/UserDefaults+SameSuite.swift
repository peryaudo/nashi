// SPDX-License-Identifier: Apache-2.0

// Whether two objects write to one domain. SwiftUI calls this Nashi-owned Swift ABI bridge.
@_silgen_name("_NashiUserDefaultsWritesSameSuite")
@usableFromInline
internal func nashiWritesSameSuite(_ first: UserDefaults, _ second: UserDefaults) -> Bool {
    first.writeDomain == second.writeDomain
}

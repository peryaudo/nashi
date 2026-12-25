// SPDX-License-Identifier: Apache-2.0

extension UserDefaults {
    /// Whether `other` writes to the domain this object writes to.
    @_spi(Nashi) public func nashiWritesSameSuite(as other: UserDefaults) -> Bool {
        other.writeDomain == writeDomain
    }
}

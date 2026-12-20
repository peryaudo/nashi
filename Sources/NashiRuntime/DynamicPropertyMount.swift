// SPDX-License-Identifier: Apache-2.0

// The renderer supplies its environment and retains per-property storage at each
// mounted field. Keeping this interface here avoids coupling framework targets.
public protocol ExternalMountProperty {
    @MainActor mutating func mount(environment: Any, storage: inout Any?, initialRender: Bool,
                                  invalidate: @escaping @Sendable () -> Void, refresh: () -> Void)
    func sameInput(as other: Any) -> Bool
}

public protocol ExternalMountStorage {
    func observedChange()
}

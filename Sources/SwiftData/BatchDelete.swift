// SPDX-License-Identifier: Apache-2.0
// Behavior: docs/spec/SwiftData/Store.md, "Batch delete".
import Foundation

extension ModelContext {
    public func delete<T>(
        model: T.Type,
        where predicate: Predicate<T>? = nil,
        includeSubclasses: Bool = true
    ) throws where T: PersistentModel {
        // The target has no model inheritance, so `includeSubclasses` selects nothing.
        for match in try fetch(FetchDescriptor(predicate: predicate)) { delete(match) }
    }
}

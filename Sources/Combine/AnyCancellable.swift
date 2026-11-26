// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A cancellable object that hides what it cancels and cancels when it is deinitialized.
public final class AnyCancellable: Cancellable, Hashable {
    public init(_ cancel: @escaping () -> Void) {
        nashiUnimplemented("AnyCancellable.init(_:)")
    }

    public init<C>(_ canceller: C) where C: Cancellable {
        nashiUnimplemented("AnyCancellable.init(_:)")
    }

    public func cancel() {
        nashiUnimplemented("AnyCancellable.cancel()")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("AnyCancellable.hash(into:)")
    }

    public static func == (lhs: AnyCancellable, rhs: AnyCancellable) -> Bool {
        nashiUnimplemented("AnyCancellable.==(_:_:)")
    }

    public func store<C>(in collection: inout C) where C: RangeReplaceableCollection, C.Element == AnyCancellable {
        nashiUnimplemented("AnyCancellable.store(in:)")
    }

    public func store(in set: inout Set<AnyCancellable>) {
        nashiUnimplemented("AnyCancellable.store(in:)")
    }
}

extension Cancellable {
    /// Stores a type-erased form of this cancellable in the collection.
    public func store<C>(in collection: inout C) where C: RangeReplaceableCollection, C.Element == AnyCancellable {
        nashiUnimplemented("Cancellable.store(in:)")
    }

    /// Stores a type-erased form of this cancellable in the set.
    public func store(in set: inout Set<AnyCancellable>) {
        nashiUnimplemented("Cancellable.store(in:)")
    }
}

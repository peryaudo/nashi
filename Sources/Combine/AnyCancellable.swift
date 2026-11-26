// SPDX-License-Identifier: Apache-2.0

/// A cancellable object that hides what it cancels and cancels when it is deinitialized.
public final class AnyCancellable: Cancellable, Hashable {
    /// What `cancel()` runs; `nil` once it has run.
    private var cancelBody: (() -> Void)?

    public init(_ cancel: @escaping () -> Void) {
        cancelBody = cancel
    }

    public init<C>(_ canceller: C) where C: Cancellable {
        cancelBody = { canceller.cancel() }
    }

    deinit {
        cancel()
    }

    public func cancel() {
        guard let body = cancelBody else { return }
        cancelBody = nil
        body()
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }

    public static func == (lhs: AnyCancellable, rhs: AnyCancellable) -> Bool {
        lhs === rhs
    }

    public func store<C>(in collection: inout C) where C: RangeReplaceableCollection, C.Element == AnyCancellable {
        collection.append(self)
    }

    public func store(in set: inout Set<AnyCancellable>) {
        set.insert(self)
    }
}

extension Cancellable {
    /// Stores a type-erased form of this cancellable in the collection.
    public func store<C>(in collection: inout C) where C: RangeReplaceableCollection, C.Element == AnyCancellable {
        AnyCancellable(self).store(in: &collection)
    }

    /// Stores a type-erased form of this cancellable in the set.
    public func store(in set: inout Set<AnyCancellable>) {
        AnyCancellable(self).store(in: &set)
    }
}

// SPDX-License-Identifier: Apache-2.0

import Foundation

/// Storage of a property of another module whose changes are drawn in a transaction of its own.
@_spi(NashiImplementation) public protocol TransactionalMountStorage: AnyObject {
    @MainActor var changeTransaction: Transaction? { get }
}

/// The changes told of off the main thread by one maker, which reach the main thread together: a view
/// is not drawn between two of them, which may bring different transactions.
final class ExternalChangeBatch {
    private static let key = "Nashi.ExternalChangeBatch"
    static var current: ExternalChangeBatch? { Thread.current.threadDictionary[key] as? ExternalChangeBatch }
    var changes: [(node: WeakNode, slot: [Int])] = []

    static func collect(_ body: () -> Void) {
        guard !Thread.isMainThread, current == nil else { return body() }
        let batch = ExternalChangeBatch()
        Thread.current.threadDictionary[key] = batch
        body()
        Thread.current.threadDictionary[key] = nil
        guard !batch.changes.isEmpty else { return }
        nonisolated(unsafe) let changes = batch.changes
        DispatchQueue.main.async {
            MainActor.assumeIsolated {
                for change in changes { change.node.value?.externalInputChanged(at: change.slot) }
                for change in changes { change.node.value?.engine?.host?.window?.layoutIfNeeded() }
            }
        }
    }
}

@_spi(NashiImplementation) public func deliveringExternalChangesTogether(_ body: () -> Void) {
    ExternalChangeBatch.collect(body)
}

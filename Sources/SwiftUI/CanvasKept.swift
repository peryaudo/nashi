// SPDX-License-Identifier: Apache-2.0

import Foundation

/// What filters made of the last shapes, so that a blurred or shadowed shape is filtered once while
/// it, its radius and the rest of its filters stay, wherever on the layer it moves by whole pixels.
internal final class CanvasKept: @unchecked Sendable {
    struct Key: Equatable {
        /// The shape as covered, row by row.
        let pixels: [UInt32]
        let width: Int
        let color: UInt32?
        let paintAlpha: Double
        let exact: Bool
        let filters: [[Double]]

        static func == (a: Key, b: Key) -> Bool {
            a.width == b.width && a.pixels.count == b.pixels.count && a.color == b.color && a.paintAlpha == b.paintAlpha
                && a.exact == b.exact && a.filters == b.filters && a.pixels == b.pixels
        }
    }

    static let shared = CanvasKept()

    // A bound on the memory kept, not an observed limit: in words of shapes and of their layers.
    private static let capacity = 1 << 24

    private let lock = NSLock()
    private var entries: [(key: Key, layers: [[UInt32]])] = []
    private var words = 0

    func layers(for key: Key, _ make: () -> [[UInt32]]) -> [[UInt32]] {
        lock.lock()
        let found = entries.lastIndex { $0.key == key }.map { entries.remove(at: $0) }
        if let found { entries.append(found) }
        lock.unlock()
        if let found { return found.layers }
        let layers = make()
        let size = { (entry: (key: Key, layers: [[UInt32]])) in entry.layers.reduce(entry.key.pixels.count) { $0 + $1.count } }
        let added = (key: key, layers: layers)
        guard size(added) <= Self.capacity else { return layers }
        lock.lock()
        defer { lock.unlock() }
        entries.append(added)
        words += size(added)
        while words > Self.capacity { words -= size(entries.removeFirst()) }
        return layers
    }
}

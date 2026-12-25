// SPDX-License-Identifier: Apache-2.0
// The passes in a row that only layouts asked for (docs/spec/SwiftUI/ScrollContainers.md,
// "A layout that does not rest").
import Foundation

internal struct LayoutRounds {
    static let bound = 16
    private var ask: (view: String, reason: String)?
    private var changed = false
    private var count = 0
    private var frame: CGRect?

    /// State, input or the environment changed.
    mutating func noteChange() { changed = true }

    /// A layout needs another pass because of what it measured itself.
    mutating func noteLayout(of view: String, because reason: String) { ask = (view, reason) }

    mutating func endPass(frame next: CGRect) {
        defer { (ask, changed, frame) = (nil, false, next) }
        guard let ask, !changed, next == frame else {
            count = 0
            return
        }
        count += 1
        if count >= Self.bound {
            preconditionFailure("SwiftUI: the layout does not come to rest: \(ask.view) asked for another pass "
                + "\(count) times in a row, the last time because \(ask.reason), though no state, input or "
                + "size of the app changed")
        }
    }
}

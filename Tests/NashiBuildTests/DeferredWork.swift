// SPDX-License-Identifier: Apache-2.0
// The wait of the SwiftUI test programs for what a change leaves to later turns of the run loop.
import Foundation
import UIKit

@MainActor private final class Turn {
    var done = false
}

/// Lays `window` out and runs the main run loop until `seconds` have passed, so that a timer due by
/// then has fired, and then through ten turns, each behind the work the one before left queued. A
/// loaded machine takes longer and does no less: a fixed wait would end with work still queued.
@MainActor func waitForDeferredWork(_ window: UIWindow, seconds: TimeInterval = 0.05) {
    window.layoutIfNeeded()
    let due = Date(timeIntervalSinceNow: seconds)
    while Date() < due { _ = RunLoop.main.run(mode: .default, before: due) }
    for _ in 0..<10 {
        window.layoutIfNeeded()
        let turn = Turn()
        // Behind the blocks of the run loop, and then behind those of the main queue.
        RunLoop.main.perform {
            DispatchQueue.main.async { MainActor.assumeIsolated { turn.done = true } }
        }
        // As long as HANG_LIMIT of the Python tests.
        let limit = Date(timeIntervalSinceNow: 300)
        while !turn.done {
            if Date() > limit { fatalError("the main run loop did not reach its next turn") }
            _ = RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
        }
    }
    window.layoutIfNeeded()
}

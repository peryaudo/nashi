// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_sable_meridian_thimble(_ r: Recorder) {
    final class Cell: @unchecked Sendable { var value: [Double] = [] }
    let cell = Cell()
    UITraitCollection(displayScale: 3).performAsCurrent {
        let done = DispatchSemaphore(value: 0)
        let worker = Thread { @Sendable in
            UITraitCollection(displayScale: 1.5).performAsCurrent {
                cell.value.append(Double(UITraitCollection.current.displayScale))
            }
            done.signal()
        }
        worker.start()
        r.record("done", done.wait(timeout: .now() + 0.5) == .success)
        r.record("caller", Double(UITraitCollection.current.displayScale))
    }
    r.record("worker", cell.value)
}

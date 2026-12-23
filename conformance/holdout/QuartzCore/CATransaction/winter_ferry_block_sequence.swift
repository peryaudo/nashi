// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Log: @unchecked Sendable {
    var entries: [String] = []
}

@MainActor
func probe_QuartzCore_CATransaction_winter_ferry_block_sequence(_ r: Recorder) {
    let log = Log()
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setCompletionBlock { log.entries.append("deck") }
    CATransaction.begin()
    CATransaction.setCompletionBlock { log.entries.append("cabin") }
    CATransaction.begin()
    CATransaction.setCompletionBlock { log.entries.append("hold") }
    CATransaction.commit()
    r.record("one", log.entries)
    CATransaction.commit()
    r.record("two", log.entries)
    CATransaction.commit()
    r.record("three", log.entries)
    ProbeRunLoop.run(for: 0.05)
    r.record("end", log.entries)
    CATransaction.flush()
}

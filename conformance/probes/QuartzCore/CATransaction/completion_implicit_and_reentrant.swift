// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Log: @unchecked Sendable {
    var entries: [String] = []
}

@MainActor
func probe_QuartzCore_CATransaction_completion_implicit_and_reentrant(_ r: Recorder) {
    let log = Log()
    CATransaction.flush()
    CATransaction.setCompletionBlock {
        log.entries.append("first")
        CATransaction.setCompletionBlock { log.entries.append("second") }
        log.entries.append("first end")
    }
    r.record("afterSet", log.entries)
    CATransaction.flush()
    r.record("afterFlush", log.entries)
    ProbeRunLoop.run(for: 0.05)
    r.record("afterTurn", log.entries)
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    r.record("atEnd", log.entries)
    log.entries = []
    CATransaction.setCompletionBlock { log.entries.append("third") }
    ProbeRunLoop.run(for: 0.05)
    r.record("turnWithoutFlush", log.entries)
    CATransaction.flush()
}

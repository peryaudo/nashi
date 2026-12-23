// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Log: @unchecked Sendable {
    var entries: [String] = []
}

@MainActor
func probe_QuartzCore_CATransaction_completion_timing(_ r: Recorder) {
    let log = Log()
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setCompletionBlock { log.entries.append(Thread.isMainThread ? "main" : "other") }
    r.record("afterSet", log.entries)
    CATransaction.commit()
    r.record("afterCommit", log.entries)
    CATransaction.flush()
    r.record("afterFlush", log.entries)
    ProbeRunLoop.run(for: 0.05)
    r.record("afterTurn", log.entries)
}

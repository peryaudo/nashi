// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Log: @unchecked Sendable {
    var entries: [String] = []
}

@MainActor
func probe_QuartzCore_CATransaction_completion_nested_order(_ r: Recorder) {
    let log = Log()
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setCompletionBlock { log.entries.append("outer") }
    CATransaction.begin()
    CATransaction.setCompletionBlock { log.entries.append("inner") }
    CATransaction.commit()
    r.record("afterInnerCommit", log.entries)
    CATransaction.commit()
    r.record("afterOuterCommit", log.entries)
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    r.record("atEnd", log.entries)
}

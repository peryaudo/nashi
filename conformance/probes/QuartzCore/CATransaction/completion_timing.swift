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
    log.entries = []
    let block: @convention(block) () -> Void = { log.entries.append("byKey") }
    CATransaction.begin()
    CATransaction.setValue(block, forKey: kCATransactionCompletionBlock)
    r.record("byKeyGetterNil", CATransaction.completionBlock() == nil)
    r.record("byKeyValuePresent", CATransaction.value(forKey: kCATransactionCompletionBlock) != nil)
    r.record("byKeyAtOnce", log.entries)
    CATransaction.commit()
    r.record("byKeyAfterCommit", log.entries)
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    r.record("byKeyAfterTurn", log.entries)
}

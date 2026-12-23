// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Log: @unchecked Sendable {
    var entries: [String] = []
}

@MainActor
func probe_QuartzCore_CATransaction_completion_replaced(_ r: Recorder) {
    let log = Log()
    CATransaction.flush()
    CATransaction.begin()
    CATransaction.setCompletionBlock { log.entries.append("first") }
    CATransaction.setCompletionBlock { log.entries.append("second") }
    r.record("afterReplace", log.entries)
    let same = CATransaction.completionBlock()
    r.record("sameScopeNil", same == nil)
    CATransaction.begin()
    let inner = CATransaction.completionBlock()
    r.record("innerScopeNil", inner == nil)
    let beforeCalls = log.entries.count
    inner?()
    r.record("innerCallRan", Array(log.entries.dropFirst(beforeCalls)))
    CATransaction.commit()
    let beforeSame = log.entries.count
    same?()
    r.record("sameCallRan", Array(log.entries.dropFirst(beforeSame)))
    log.entries = []
    CATransaction.commit()
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    r.record("afterCommit", log.entries)
    log.entries = []
    CATransaction.begin()
    CATransaction.setCompletionBlock { log.entries.append("third") }
    CATransaction.setCompletionBlock(nil)
    r.record("afterNil", log.entries)
    r.record("getterAfterNil", CATransaction.completionBlock() == nil)
    CATransaction.commit()
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    r.record("afterNilCommit", log.entries)
}

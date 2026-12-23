// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Log: @unchecked Sendable {
    var entries: [String] = []
}

@MainActor
func probe_QuartzCore_CATransaction_juniper_station_block_instant(_ r: Recorder) {
    let log = Log()
    CATransaction.flush()
    CATransaction.setCompletionBlock { log.entries.append("platform") }
    r.record("set", log.entries)
    ProbeRunLoop.run(for: 0.05)
    r.record("turn", log.entries)
    CATransaction.begin()
    CATransaction.setCompletionBlock { log.entries.append("signal") }
    CATransaction.commit()
    r.record("commit", log.entries)
    ProbeRunLoop.run(for: 0.05)
    r.record("end", log.entries)
    CATransaction.flush()
}

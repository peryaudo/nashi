// SPDX-License-Identifier: Apache-2.0
// B8: four blocks queued alternately with perform(_:) and perform(inModes: [.default]): the order
// they run in.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

func probe_Foundation_RunLoop_b8_order_mixed(_ r: Recorder) {
    let log = Log()
    RunLoop.current.perform { log.items.append("plain1") }
    RunLoop.current.perform(inModes: [.default]) { log.items.append("modes1") }
    RunLoop.current.perform { log.items.append("plain2") }
    RunLoop.current.perform(inModes: [.default]) { log.items.append("modes2") }
    ProbeRunLoop.run(until: { log.items.count >= 4 }, timeout: 0.3)
    r.record("order", log.items)
}

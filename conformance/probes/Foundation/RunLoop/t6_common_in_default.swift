// SPDX-License-Identifier: Apache-2.0
// T6: a due timer added under RunLoop.Mode.common fires in a run of the default mode.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_t6_common_in_default(_ r: Recorder) {
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: .common)
    ProbeRunLoop.run(until: { log.fired > 0 }, timeout: 0.3)
    r.record("fired", log.fired)
    timer.invalidate()
}

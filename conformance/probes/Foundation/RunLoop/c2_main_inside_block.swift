// SPDX-License-Identifier: Apache-2.0
// C2: inside a block queued on RunLoop.main and seen to run, RunLoop.current is RunLoop.main.
// The host calls probes on the main actor (ProbeKit's registry), so this asks nothing of the host.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var ran = false
    var same = false
}

func probe_Foundation_RunLoop_c2_main_inside_block(_ r: Recorder) {
    let log = Log()
    RunLoop.main.perform {
        log.same = RunLoop.current === RunLoop.main
        log.ran = true
    }
    ProbeRunLoop.run(until: { log.ran })
    r.record("ran", log.ran)
    r.record("current_is_main", log.same)
}

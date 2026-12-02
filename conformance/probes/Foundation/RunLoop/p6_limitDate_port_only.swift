// SPDX-License-Identifier: Apache-2.0
// P6: limitDate(forMode:) for a mode that holds only a port: nil or not, and the distant future or
// not.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_p6_limitDate_port_only(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.p6_limitDate_port_only.A")
    let port = Port()
    RunLoop.current.add(port, forMode: mode)
    let limit = RunLoop.current.limitDate(forMode: mode)
    r.record("is_nil", limit == nil)
    r.record("is_distant_future", limit == Date.distantFuture)
    RunLoop.current.remove(port, forMode: mode)
}

// SPDX-License-Identifier: Apache-2.0
// L4: the descriptions of a mode and the children of its mirror.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_l4_description(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.x")
    r.record("describing", String(describing: mode))
    r.record("reflecting", String(reflecting: mode))
    r.record("mirror_children", Mirror(reflecting: mode).children.count)
}

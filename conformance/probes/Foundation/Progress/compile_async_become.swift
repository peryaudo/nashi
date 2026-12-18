// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
private func check(_ p: Progress) async { p.becomeCurrent(withPendingUnitCount: 1) }
func probe_Foundation_Progress_compile_async_become(_ r: Recorder) {
    r.record("compiled", true)
}

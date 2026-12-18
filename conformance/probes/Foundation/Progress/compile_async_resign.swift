// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
private func check(_ p: Progress) async { p.resignCurrent() }
func probe_Foundation_Progress_compile_async_resign(_ r: Recorder) {
    r.record("compiled", true)
}

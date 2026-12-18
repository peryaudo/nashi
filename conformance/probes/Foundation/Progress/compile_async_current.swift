// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
private func checkSynchronously(_ p: Progress) { _ = Progress.current() }
private func check(_ p: Progress) async { checkSynchronously(p) }
func probe_Foundation_Progress_compile_async_current(_ r: Recorder) {
    r.record("compiled", true)
}

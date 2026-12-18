// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
private func check(_ p: Progress) async { _ = Progress.current() }
func probe_Foundation_Progress_compile_async_current(_ r: Recorder) {
    r.record("compiled", true)
}

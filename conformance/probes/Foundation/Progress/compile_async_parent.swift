// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
private func check(_ p: Progress) async { _ = Progress(parent: nil) }
func probe_Foundation_Progress_compile_async_parent(_ r: Recorder) {
    r.record("compiled", true)
}

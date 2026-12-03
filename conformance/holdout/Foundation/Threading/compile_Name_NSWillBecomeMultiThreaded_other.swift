// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Name_NSWillBecomeMultiThreaded_other(_ r: Recorder) {
    let names: [NSNotification.Name] = [.NSWillBecomeMultiThreaded]
    _ = names
    r.record("compiled", true)
}

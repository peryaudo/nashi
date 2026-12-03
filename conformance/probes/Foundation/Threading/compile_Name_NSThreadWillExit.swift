// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Name_NSThreadWillExit(_ r: Recorder) {
    let name: NSNotification.Name = NSNotification.Name.NSThreadWillExit
    _ = name
    r.record("compiled", true)
}

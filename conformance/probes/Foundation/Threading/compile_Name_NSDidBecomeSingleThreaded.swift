// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Name_NSDidBecomeSingleThreaded(_ r: Recorder) {
    let name: NSNotification.Name = NSNotification.Name.NSDidBecomeSingleThreaded
    _ = name
    r.record("compiled", true)
}

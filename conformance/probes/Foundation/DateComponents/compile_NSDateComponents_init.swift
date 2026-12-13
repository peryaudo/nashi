// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_init(_ r: Recorder) {
    let f: () -> NSDateComponents = NSDateComponents.init
    _ = f
    r.record("compiled", true)
}

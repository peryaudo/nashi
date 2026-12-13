// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSUndefinedDateComponent(_ r: Recorder) {
    let v: Int = NSUndefinedDateComponent
    _ = v
    r.record("compiled", true)
}

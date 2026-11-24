// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_distantPast(_ r: Recorder) {
    let value: Date = Date.distantPast
    _ = value
    r.record("compiled", true)
}

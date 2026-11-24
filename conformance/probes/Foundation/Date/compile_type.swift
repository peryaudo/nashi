// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_type(_ r: Recorder) {
    let type: Date.Type = Date.self
    _ = type
    r.record("compiled", true)
}

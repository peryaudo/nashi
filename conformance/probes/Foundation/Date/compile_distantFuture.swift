// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_distantFuture(_ r: Recorder) {
    let value: Date = Date.distantFuture
    _ = value
    r.record("compiled", true)
}

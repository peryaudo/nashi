// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_init(_ r: Recorder) {
    let make: () -> Date = Date.init
    _ = make
    r.record("compiled", true)
}

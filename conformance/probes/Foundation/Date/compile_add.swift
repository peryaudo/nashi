// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_add(_ r: Recorder) {
    let add: (Date, TimeInterval) -> Date = (+)
    _ = add
    r.record("compiled", true)
}

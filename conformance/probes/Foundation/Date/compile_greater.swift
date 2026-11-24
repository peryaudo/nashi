// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_greater(_ r: Recorder) {
    let greater: (Date, Date) -> Bool = (>)
    _ = greater
    r.record("compiled", true)
}

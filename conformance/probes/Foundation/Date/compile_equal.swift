// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_equal(_ r: Recorder) {
    let equal: (Date, Date) -> Bool = (==)
    _ = equal
    r.record("compiled", true)
}

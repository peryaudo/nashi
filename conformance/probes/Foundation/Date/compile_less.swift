// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_less(_ r: Recorder) {
    let less: (Date, Date) -> Bool = (<)
    _ = less
    r.record("compiled", true)
}

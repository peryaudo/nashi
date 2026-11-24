// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_now(_ r: Recorder) {
    func read() -> Date { Date.now }
    let reader: () -> Date = read
    _ = reader
    r.record("compiled", true)
}

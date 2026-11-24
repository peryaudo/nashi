// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_addingTimeInterval(_ r: Recorder) {
    let adding: (Date) -> (TimeInterval) -> Date = Date.addingTimeInterval(_:)
    _ = adding
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_autoupdatingCurrent(_ r: Recorder) {
    let get: () -> Calendar = { Calendar.autoupdatingCurrent }
    _ = get
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_current(_ r: Recorder) {
    let get: () -> Calendar = { Calendar.current }
    _ = get
    r.record("compiled", true)
}

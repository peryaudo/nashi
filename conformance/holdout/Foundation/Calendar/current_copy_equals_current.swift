// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_current_copy_equals_current(_ r: Recorder) {
    let copy = Calendar.current
    r.record("equal", copy == Calendar.current)
}

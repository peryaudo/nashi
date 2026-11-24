// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_current_equals_itself(_ r: Recorder) {
    r.record("equal", Calendar.current == Calendar.current)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_autoupdatingCurrent_not_equal_to_current(_ r: Recorder) {
    r.record("equal", Calendar.autoupdatingCurrent == Calendar.current)
}

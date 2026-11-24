// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_autoupdatingCurrent_equals_itself(_ r: Recorder) {
    r.record("equal", Calendar.autoupdatingCurrent == Calendar.autoupdatingCurrent)
}

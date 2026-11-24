// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_gregorian_iso8601_differ(_ r: Recorder) {
    r.record("equal", Calendar.Identifier.gregorian == Calendar.Identifier.iso8601)
    r.record("islamicEqual", Calendar.Identifier.islamic == Calendar.Identifier.islamicCivil)
}

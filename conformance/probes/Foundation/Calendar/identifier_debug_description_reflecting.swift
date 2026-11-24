// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_debug_description_reflecting(_ r: Recorder) {
    let id = Calendar.Identifier.republicOfChina
    r.record("reflecting", String(reflecting: id))
    r.record("describing", String(describing: id))
}

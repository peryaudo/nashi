// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_debug_description_common(_ r: Recorder) {
    let ids: [Calendar.Identifier] = [.gregorian, .iso8601, .buddhist, .japanese, .hebrew, .chinese]
    r.record("texts", ids.map { $0.debugDescription })
}

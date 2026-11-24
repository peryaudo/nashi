// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_of_copy(_ r: Recorder) {
    var cal = Calendar(identifier: .persian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let copy = cal
    r.record("same", copy.identifier == cal.identifier)
    r.record("isPersian", copy.identifier == .persian)
}

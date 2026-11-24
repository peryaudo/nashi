// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_description_changes_with_identifier(_ r: Recorder) {
    var a = Calendar(identifier: .gregorian)
    a.timeZone = TimeZone(identifier: "UTC")!
    a.locale = Locale(identifier: "en_US")
    var b = Calendar(identifier: .buddhist)
    b.timeZone = TimeZone(identifier: "UTC")!
    b.locale = Locale(identifier: "en_US")
    r.record("equal", a.description == b.description)
}

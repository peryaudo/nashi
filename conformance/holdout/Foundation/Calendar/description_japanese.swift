// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_description_japanese(_ r: Recorder) {
    var cal = Calendar(identifier: .japanese)
    cal.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    cal.locale = Locale(identifier: "ja_JP")
    r.record("description", cal.description)
}

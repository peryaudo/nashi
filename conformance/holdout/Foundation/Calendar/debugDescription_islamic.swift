// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_debugDescription_islamic(_ r: Recorder) {
    var cal = Calendar(identifier: .islamicUmmAlQura)
    cal.timeZone = TimeZone(identifier: "Asia/Riyadh")!
    cal.locale = Locale(identifier: "ar_SA")
    r.record("debugDescription", cal.debugDescription)
}

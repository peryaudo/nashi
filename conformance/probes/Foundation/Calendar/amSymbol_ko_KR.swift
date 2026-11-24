// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_amSymbol_ko_KR(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "ko_KR")
    r.record("am", cal.amSymbol)
    r.record("pm", cal.pmSymbol)
}

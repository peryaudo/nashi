// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_calendar_and_timezone_of_locale(_ r: Recorder) {
    for s in ["en_US", "th_TH", "ar_SA", "ja_JP@calendar=japanese", "en_US@calendar=buddhist", "en-US-u-ca-islamic", "fa_IR", "he_IL", "xx_YY", ""] {
        let l = Locale(identifier: s)
        r.record("i:" + s, ["\(l.calendar.identifier)", "\(l.calendar.locale?.identifier ?? "nil")", "\(l.timeZone?.identifier ?? "nil")"])
    }
}

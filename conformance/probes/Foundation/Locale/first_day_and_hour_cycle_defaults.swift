// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_first_day_and_hour_cycle_defaults(_ r: Recorder) {
    for s in ["en_US", "en_GB", "fr_FR", "de_DE", "ja_JP", "ar_EG", "he_IL", "hi_IN", "en_US@fw=mon", "en_US@hc=h23", "en_GB@hc=h12", "de_DE@hc=h11"] {
        let l = Locale(identifier: s)
        r.record("i:" + s, ["\(l.firstDayOfWeek)", "\(l.hourCycle)"])
    }
}

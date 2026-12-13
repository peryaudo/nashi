// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_language_properties_of_other_locales(_ r: Recorder) {
    let ids: [String] = ["en_AU", "es_MX", "it_IT", "ko_KR", "nl_BE", "sv_SE", "zh_Hans_CN", "pt_PT"]
    for s in ids {
        let l = Locale(identifier: s)
        r.record("i:" + s, ["\(l.language.languageCode?.identifier ?? "nil")", "\(l.language.script?.identifier ?? "nil")", "\(l.language.region?.identifier ?? "nil")", "\(l.region?.identifier ?? "nil")", "\(l.subdivision?.identifier ?? "nil")", "\(l.variant?.identifier ?? "nil")", "\(l.currency?.identifier ?? "nil")", l.collation.identifier, l.measurementSystem.identifier, l.numberingSystem.identifier, "\(l.firstDayOfWeek)", "\(l.hourCycle)"])
    }
}

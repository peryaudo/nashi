// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_code_properties_of_other_locales(_ r: Recorder) {
    let ids: [String] = ["en_AU", "es_MX", "it_IT", "ko_KR", "nl_BE", "sv_SE", "zh_Hans_CN", "pt_PT"]
    for s in ids {
        let l = Locale(identifier: s)
        r.record("i:" + s, ["\(l.languageCode ?? "nil")", "\(l.regionCode ?? "nil")", "\(l.scriptCode ?? "nil")", "\(l.variantCode ?? "nil")", "\(l.collationIdentifier ?? "nil")", "\(l.collatorIdentifier ?? "nil")", "\(l.currencyCode ?? "nil")", "\(l.calendar.identifier)", "\(l.usesMetricSystem)", "\(l.timeZone?.identifier ?? "nil")"])
    }
}

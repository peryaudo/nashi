// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_metric_system_of_locales_other(_ r: Recorder) {
    for s in ["en_AU", "en_CA", "es_MX", "pt_BR", "en_GB@ms=uksystem", "fr_FR@ms=ussystem"] {
        let l = Locale(identifier: s)
        r.record("i:" + s, [l.measurementSystem.identifier, "\(l.usesMetricSystem)"])
    }
}

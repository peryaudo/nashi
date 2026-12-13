// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_metric_system_of_locales(_ r: Recorder) {
    for s in ["en_US", "en_GB", "fr_FR", "ja_JP", "de_DE", "en_US@ms=metric", "en_GB@ms=ussystem", "en_GB@rg=US", "", "xx_YY", "en_US_POSIX", "my_MM", "en_LR"] {
        let l = Locale(identifier: s)
        r.record("i:" + s, [l.measurementSystem.identifier, "\(l.usesMetricSystem)", "\(l.measurementSystem == .metric)", "\(l.measurementSystem == .us)", "\(l.measurementSystem == .uk)"])
    }
}

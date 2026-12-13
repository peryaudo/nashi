// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_identifier_canonicalization(_ r: Recorder) {
    for s in ["en_GB", "es_ES_PREEURO", "zh-Hant_HK_POSIX@collation=pinyin;currency=CNY", "en-US", "EN_us", "", "xx_YY", "root"] {
        r.record("i:" + s, NSLocale(localeIdentifier: s).localeIdentifier)
    }
}

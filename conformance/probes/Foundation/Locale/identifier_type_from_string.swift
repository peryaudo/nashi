// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_identifier_type_from_string(_ r: Recorder) {
    let inputs: [String] = ["en_US", "en-US", "EN_us", "en_us", "en", "en-u-ca-japanese", "en@calendar=japanese", "en_US@calendar=japanese;numbers=arab", "en-US-u-nu-arab-ca-japanese", "zh_Hant_HK", "zh-Hant-HK", "sr_Latn", "en_POSIX", "iw_IL", "no_NO", "xx_YY", "", "root", "123", "en_US_POSIX"]
    for s in inputs {
        r.record("i:" + s, [Locale.identifier(.icu, from: s), Locale.identifier(.bcp47, from: s), Locale.identifier(.cldr, from: s)])
    }
}

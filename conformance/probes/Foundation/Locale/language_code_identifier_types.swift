// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_language_code_identifier_types(_ r: Recorder) {
    for s in ["en", "eng", "haw", "zz", "mul", "EN", "fr", "fra", "und", "zxx", "mis", ""] {
        let c = Locale.LanguageCode(s)
        r.record("i:" + s, [c.identifier(.alpha2), c.identifier(.alpha3)])
    }
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_exemplar_character_set(_ r: Recorder) {
    for s in ["en_US", "ja_JP", "ar_EG", "xx_YY"] {
        let set = Locale(identifier: s).exemplarCharacterSet
        let ns = NSLocale(localeIdentifier: s).exemplarCharacterSet
        let probes: [Unicode.Scalar] = ["a", "z", "é", "あ", "ا", "1", " "]
        r.record("i:" + s, ["\(set == nil)"] + probes.map { "\(set?.contains($0) ?? false)" })
        r.record("n:" + s, probes.map { "\(ns.contains($0))" })
    }
}

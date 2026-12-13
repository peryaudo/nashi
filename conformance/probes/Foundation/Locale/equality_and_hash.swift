// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_equality_and_hash(_ r: Recorder) {
    let a = Locale(identifier: "en_US")
    let b = Locale(identifier: "en-US")
    let c = Locale(identifier: "en_GB")
    let d = Locale(identifier: "en_US@calendar=japanese")
    r.record("sameString", a == Locale(identifier: "en_US"))
    r.record("hyphen", a == b)
    r.record("differentRegion", a == c)
    r.record("keyword", a == d)
    r.record("hashSameString", a.hashValue == Locale(identifier: "en_US").hashValue)
    r.record("hashHyphen", a.hashValue == b.hashValue)
    r.record("lowercase", a == Locale(identifier: "en_us"))
    r.record("empty", Locale(identifier: "") == Locale(identifier: ""))
}

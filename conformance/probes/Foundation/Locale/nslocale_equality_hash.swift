// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_equality_hash(_ r: Recorder) {
    let a = NSLocale(localeIdentifier: "en_US")
    r.record("same", a.isEqual(NSLocale(localeIdentifier: "en_US")))
    r.record("hyphen", a.isEqual(NSLocale(localeIdentifier: "en-US")))
    r.record("different", a.isEqual(NSLocale(localeIdentifier: "en_GB")))
    r.record("bridged", a.isEqual(Locale(identifier: "en_US") as NSLocale))
    r.record("hashSame", a.hash == NSLocale(localeIdentifier: "en_US").hash)
    r.record("hashHyphen", a.hash == NSLocale(localeIdentifier: "en-US").hash)
    r.record("string", a.isEqual("en_US"))
    r.record("nil", a.isEqual(nil))
    r.record("self", a.isEqual(a))
}

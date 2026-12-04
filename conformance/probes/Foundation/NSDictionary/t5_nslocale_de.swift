// SPDX-License-Identifier: Apache-2.0
// T5: description(withLocale: NSLocale(localeIdentifier: "de_DE")) of {"a": NSNumber(value: 1.5)}: the exact string.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

func probe_Foundation_NSDictionary_t5_nslocale_de(_ r: Recorder) {
    let d = native([("a", NSNumber(value: 1.5))])
    let locale: Any? = NSLocale(localeIdentifier: "de_DE")
    r.record("text", d.description(withLocale: locale))
}

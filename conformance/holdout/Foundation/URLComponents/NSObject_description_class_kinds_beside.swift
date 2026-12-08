// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

struct URLComponentsHoldDescBox {
    enum Inner {
        final class Deep: NSObject {}
    }
}
final class URLComponentsHoldDescPair<A, B>: NSObject {}

func probe_Foundation_URLComponents_NSObject_description_class_kinds_beside(_ r: Recorder) {
    let deep = URLComponentsHoldDescBox.Inner.Deep()
    let pair = URLComponentsHoldDescPair<String, [Int]>()
    r.record("deepDescription", maskedHoldDescription(deep.description))
    r.record("deepDebugDescription", maskedHoldDescription(deep.debugDescription))
    r.record("pairDescription", maskedHoldDescription(pair.description))
    r.record("pairDebugDescription", maskedHoldDescription(pair.debugDescription))
    withExtendedLifetime((deep, pair)) {}
}

fileprivate func maskedHoldDescription(_ name: String) -> String {
    let module = String(#fileID.prefix(while: { $0 != "/" }))
    var t = name.replacingOccurrences(of: "\(module.utf8.count)\(module)", with: "<mangledModule>")
    t = t.replacingOccurrences(of: module + ".", with: "<module>.")
    if let r = t.range(of: ": 0x"), let end = t.range(of: ">", options: .backwards), r.upperBound <= end.lowerBound {
        t.replaceSubrange(r.upperBound..<end.lowerBound, with: "<address>")
    }
    return t
}

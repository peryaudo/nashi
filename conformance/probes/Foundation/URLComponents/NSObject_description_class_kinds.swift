// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class URLComponentsDescTop: NSObject {}
final class URLComponentsDescOuter {
    final class Nested: NSObject {}
}
final class URLComponentsDescGeneric<T>: NSObject {}
private final class URLComponentsDescPrivate: NSObject {}

func probe_Foundation_URLComponents_NSObject_description_class_kinds(_ r: Recorder) {
    final class Local: NSObject {}
    let objects: [(String, NSObject)] = [
        ("top", URLComponentsDescTop()),
        ("nested", URLComponentsDescOuter.Nested()),
        ("local", Local()),
        ("private", URLComponentsDescPrivate()),
        ("generic", URLComponentsDescGeneric<Int>()),
    ]
    for (key, object) in objects {
        r.record(key + "Description", maskedDescription(object.description))
        r.record(key + "DebugDescription", maskedDescription(object.debugDescription))
    }
    withExtendedLifetime(objects.map { $0.1 }) {}
}

// Module name, private-discriminator hash and address differ between runs; all are masked.
fileprivate func maskedDescription(_ name: String) -> String {
    let module = String(#fileID.prefix(while: { $0 != "/" }))
    var t = name.replacingOccurrences(of: "\(module.utf8.count)\(module)", with: "<mangledModule>")
    t = t.replacingOccurrences(of: module + ".", with: "<module>.")
    var out = ""
    var rest = Substring(t)
    while let r = rest.range(of: "P33_") {
        out += rest[..<r.upperBound]
        out += "<hash>"
        rest = rest[r.upperBound...].dropFirst(32)
    }
    out += rest
    if let r = out.range(of: ": 0x"), let end = out.range(of: ">", options: .backwards), r.upperBound <= end.lowerBound {
        out.replaceSubrange(r.upperBound..<end.lowerBound, with: "<address>")
    }
    return out
}

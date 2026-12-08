// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class URLComponentsProbeGeneric<T> {}

func probe_Foundation_URLComponents_NSStringFromClass_generic_class(_ r: Recorder) {
    let ofInt = NSStringFromClass(URLComponentsProbeGeneric<Int>.self)
    let ofString = NSStringFromClass(URLComponentsProbeGeneric<String>.self)
    r.record("ofInt", masked(ofInt))
    r.record("ofString", masked(ofString))
    r.record("ofIntIsMangled", ofInt.hasPrefix("_Tt"))
    r.record("differ", ofInt != ofString)
}

// The probe host's module name and private-discriminator hash differ between builds; both are masked.
fileprivate func masked(_ name: String) -> String {
    let module = String(#fileID.prefix(while: { $0 != "/" }))
    var t = name.replacingOccurrences(of: "\(module.utf8.count)\(module)", with: "<mangledModule>")
    t = t.replacingOccurrences(of: module + ".", with: "<module>.")
    var out = ""
    var rest = Substring(t)
    while let r = rest.range(of: "P33_") {
        out += rest[..<r.upperBound]
        let tail = rest[r.upperBound...]
        out += "<hash>"
        rest = tail.dropFirst(32)
    }
    out += rest
    return out
}

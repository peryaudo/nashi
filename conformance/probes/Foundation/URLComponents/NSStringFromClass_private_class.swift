// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class URLComponentsProbePrivateClass {}

func probe_Foundation_URLComponents_NSStringFromClass_private_class(_ r: Recorder) {
    let name = NSStringFromClass(URLComponentsProbePrivateClass.self)
    r.record("name", masked(name))
    r.record("isMangled", name.hasPrefix("_Tt"))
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

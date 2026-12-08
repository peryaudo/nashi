// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_copy_class_name(_ r: Recorder) {
    final class Sub: NSURLQueryItem {}
    let s = Sub(name: "n", value: "v")
    let copied = s.copy(with: nil) as AnyObject
    r.record("copyClassName", masked(NSStringFromClass(type(of: copied))))
    withExtendedLifetime((s, copied)) {}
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

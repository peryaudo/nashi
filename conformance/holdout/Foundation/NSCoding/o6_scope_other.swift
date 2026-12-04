// SPDX-License-Identifier: Apache-2.0
// O6: as the public probe o6_scope, with the top-level key "top" holding a string and the
// node named "inner": inside init(coder:), containsValue for "top" and for "name".
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

final class NSC_o6_scope_other_Probe: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Bool] = [:]
    static var supportsSecureCoding: Bool { true }
    let name: String
    init(name: String) {
        self.name = name
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_o6_scope_other_Probe.log["contains_top"] = coder.containsValue(forKey: "top")
        NSC_o6_scope_other_Probe.log["contains_name"] = coder.containsValue(forKey: "name")
        name = (coder.decodeObject(of: NSString.self, forKey: "name") as String?) ?? ""
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: name), forKey: "name")
    }
}

func probe_Foundation_NSCoding_o6_scope_other(_ r: Recorder) {
    NSC_o6_scope_other_Probe.log = [:]
    let node = NSC_o6_scope_other_Probe(name: "inner")
    let data = keyedArchive { a in
        a.encode(node, forKey: "node")
        a.encode(NSString(string: "t"), forKey: "top")
    }
    let u = reader(data)
    let decoded = u?.decodeObject(of: NSC_o6_scope_other_Probe.self, forKey: "node")
    r.record("decoded", decoded != nil)
    r.record("inside_init", NSC_o6_scope_other_Probe.log)
    NSC_o6_scope_other_Probe.log = [:]
}

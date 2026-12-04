// SPDX-License-Identifier: Apache-2.0
// O6: inside init(coder:) of a Node under the top-level key "node", containsValue for the top-
// level key "top" beside it and for its own key "name".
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

final class NSC_o6_scope_Probe: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Bool] = [:]
    static var supportsSecureCoding: Bool { true }
    let name: String
    init(name: String) {
        self.name = name
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_o6_scope_Probe.log["contains_top"] = coder.containsValue(forKey: "top")
        NSC_o6_scope_Probe.log["contains_name"] = coder.containsValue(forKey: "name")
        name = (coder.decodeObject(of: NSString.self, forKey: "name") as String?) ?? ""
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: name), forKey: "name")
    }
}

func probe_Foundation_NSCoding_o6_scope(_ r: Recorder) {
    NSC_o6_scope_Probe.log = [:]
    let node = NSC_o6_scope_Probe(name: "scoped")
    let data = keyedArchive { a in
        a.encode(node, forKey: "node")
        a.encode(Int(1), forKey: "top")
    }
    let u = reader(data)
    let decoded = u?.decodeObject(of: NSC_o6_scope_Probe.self, forKey: "node")
    r.record("decoded", decoded != nil)
    r.record("inside_init", NSC_o6_scope_Probe.log)
    NSC_o6_scope_Probe.log = [:]
}

// SPDX-License-Identifier: Apache-2.0
// N3: an archive whose class was written under "probe.N3.X", read with no class mapping: the
// decode, and error.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_n3_unknown_name_Node: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let name: String
    init(name: String) {
        self.name = name
        super.init()
    }
    init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "name") else { return nil }
        self.name = name as String
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: name), forKey: "name")
    }
}

func probe_Foundation_NSCoding_n3_unknown_name(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.N3.X", for: NSC_n3_unknown_name_Node.self)
    archiver.encode(NSC_n3_unknown_name_Node(name: "mapped"), forKey: "n")
    archiver.finishEncoding()
    let data = archiver.encodedData
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)

    let node = u.decodeObject(of: NSC_n3_unknown_name_Node.self, forKey: "n")
    r.record("node_is_nil", node == nil)
    r.record("error", errorInfo(u.error))
}

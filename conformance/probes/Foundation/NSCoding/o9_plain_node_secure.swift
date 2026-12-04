// SPDX-License-Identifier: Apache-2.0
// O9: a root of a class adopting only NSCoding through
// archivedData(withRootObject:requiringSecureCoding: true): threw (domain and code) or data. May
// end the process.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_o9_plain_node_secure_PlainNode: NSObject, NSCoding {
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: "plain"), forKey: "name")
    }
}

func probe_Foundation_NSCoding_o9_plain_node_secure(_ r: Recorder) {
    let root = NSC_o9_plain_node_secure_PlainNode()
    var threw = false
    var caught: (any Error)? = nil
    var data: Data? = nil
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("data_length_positive", data.map { $0.count > 0 })
}

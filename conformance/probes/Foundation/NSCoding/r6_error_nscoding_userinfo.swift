// SPDX-License-Identifier: Apache-2.0
// R6: an NSError whose userInfo holds an object of a class adopting only NSCoding: whether it
// archives with secure coding, and how it decodes. May end the process.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_r6_error_nscoding_userinfo_Plain: NSObject, NSCoding {
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(1), forKey: "v")
    }
}

func probe_Foundation_NSCoding_r6_error_nscoding_userinfo(_ r: Recorder) {
    let root = NSError(domain: "probe.domain", code: 8, userInfo: ["plain": NSC_r6_error_nscoding_userinfo_Plain(), "k": "v"])

    var archived = false
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
        archived = true
    } catch {
        r.record("archive_error", errorInfo(error))
    }
    r.record("archived", archived)
    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSError.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    let decoded = result as? NSError
    r.record("decoded_is_nil", decoded == nil)
    r.record("user_info_keys", decoded.map { $0.userInfo.keys.sorted() })
}

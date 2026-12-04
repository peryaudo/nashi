// SPDX-License-Identifier: Apache-2.0
// R6: an NSError whose userInfo holds an object of a class adopting only NSCoding: whether it
// archives with secure coding (threw, domain and code). How such an error decodes is observed by
// r6_error_nscoding_userinfo_decode. May end the process.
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
    let positive: Bool? = archived ? (data.count > 0) : nil
    r.record("data_length_positive", positive)
}

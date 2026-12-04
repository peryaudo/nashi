// SPDX-License-Identifier: Apache-2.0
// D-3: as the public probe d3_throwing_encode, with the error "probe.d3o" code 6 and the key
// "worse": whether encodeEncodable threw that error, and whether the key is in $top.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

/// The dictionary under `$top` of an archive, or nil.
private func topScope(_ data: Data) -> [String: Any]? {
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let top = plist as? [String: Any] else { return nil }
    return top["$top"] as? [String: Any]
}

private struct NSC_d3_throwing_encode_other_Failure: Error, CustomNSError {
    static var errorDomain: String { "probe.d3o" }
    var errorCode: Int { 6 }
}

private struct NSC_d3_throwing_encode_other_Bad: Encodable {
    func encode(to encoder: any Encoder) throws {
        throw NSC_d3_throwing_encode_other_Failure()
    }
}

func probe_Foundation_NSCoding_d3_throwing_encode_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    var caught: (any Error)? = nil
    do {
        try archiver.encodeEncodable(NSC_d3_throwing_encode_other_Bad(), forKey: "worse")
    } catch {
        caught = error
    }
    archiver.encode(Int(1), forKey: "after")
    archiver.finishEncoding()
    r.record("threw", caught != nil)
    r.record("error", errorInfo(caught))
    r.record("top_keys", topScope(archiver.encodedData)?.keys.sorted())
}

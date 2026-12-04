// SPDX-License-Identifier: Apache-2.0
// D-3: encodeEncodable of a struct whose encode(to:) throws the probe's own error: whether it
// threw that error, and whether the key is in $top afterwards.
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

private struct NSC_d3_throwing_encode_Failure: Error, CustomNSError {
    static var errorDomain: String { "probe.d3" }
    var errorCode: Int { 3 }
}

private struct NSC_d3_throwing_encode_Bad: Encodable {
    func encode(to encoder: any Encoder) throws {
        throw NSC_d3_throwing_encode_Failure()
    }
}

func probe_Foundation_NSCoding_d3_throwing_encode(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    var caught: (any Error)? = nil
    do {
        try archiver.encodeEncodable(NSC_d3_throwing_encode_Bad(), forKey: "bad")
    } catch {
        caught = error
    }
    archiver.encode(Int(1), forKey: "after")
    archiver.finishEncoding()
    r.record("threw", caught != nil)
    r.record("error", errorInfo(caught))
    r.record("top_keys", topScope(archiver.encodedData)?.keys.sorted())
}

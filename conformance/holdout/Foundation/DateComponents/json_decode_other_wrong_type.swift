// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_decode_other_wrong_type(_ r: Recorder) {
    func err(_ e: Error) -> String {
        guard let d = e as? DecodingError else { return "other" }
        switch d {
        case .typeMismatch(_, let c): return "typeMismatch:" + c.codingPath.map { $0.stringValue }.joined(separator: "/")
        case .valueNotFound(_, let c): return "valueNotFound:" + c.codingPath.map { $0.stringValue }.joined(separator: "/")
        case .keyNotFound(_, let c): return "keyNotFound:" + c.codingPath.map { $0.stringValue }.joined(separator: "/")
        case .dataCorrupted(let c): return "dataCorrupted:" + c.codingPath.map { $0.stringValue }.joined(separator: "/")
        @unknown default: return "unknown"
        }
    }
    do {
        _ = try JSONDecoder().decode(DateComponents.self, from: Data("{\"month\": true}".utf8))
        r.record("result", "decoded")
    } catch {
        r.record("result", err(error))
    }
}

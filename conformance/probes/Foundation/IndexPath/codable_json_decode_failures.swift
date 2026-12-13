// SPDX-License-Identifier: Apache-2.0
// JSON decode failures: error case and coding path.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_codable_json_decode_failures(_ r: Recorder) {
    let dec = JSONDecoder()
    func fail(_ s: String) -> String {
        do { _ = try dec.decode(IndexPath.self, from: Data(s.utf8)); return "decoded" }
        catch let e as DecodingError {
            switch e {
            case .typeMismatch(_, let c): return "typeMismatch " + c.codingPath.map { $0.stringValue }.joined(separator: "/")
            case .valueNotFound(_, let c): return "valueNotFound " + c.codingPath.map { $0.stringValue }.joined(separator: "/")
            case .keyNotFound(let k, let c): return "keyNotFound " + k.stringValue + " " + c.codingPath.map { $0.stringValue }.joined(separator: "/")
            case .dataCorrupted(let c): return "dataCorrupted " + c.codingPath.map { $0.stringValue }.joined(separator: "/")
            @unknown default: return "other"
            }
        } catch { return "error" }
    }
    r.record("fraction", fail(#"{"indexes":[1.5]}"#))
    r.record("string", fail(#"{"indexes":"x"}"#))
    r.record("missing", fail("{}"))
    r.record("array", fail("[1,2]"))
}

// SPDX-License-Identifier: Apache-2.0
// U30.
import Foundation
import ProbeKit

private func decodeZone(_ r: Recorder, _ label: String, _ json: String) {
    do {
        let zone = try JSONDecoder().decode(TimeZone.self, from: Data(json.utf8))
        r.record("\(label).identifier", zone.identifier)
        r.record("\(label).autoupdating", zone == TimeZone.autoupdatingCurrent)
    } catch let error as DecodingError {
        var kind = "other"
        var path: [String] = []
        switch error {
        case .dataCorrupted(let context):
            kind = "dataCorrupted"
            path = context.codingPath.map(\.stringValue)
        case .keyNotFound(let key, let context):
            kind = "keyNotFound:\(key.stringValue)"
            path = context.codingPath.map(\.stringValue)
        case .typeMismatch(_, let context):
            kind = "typeMismatch"
            path = context.codingPath.map(\.stringValue)
        case .valueNotFound(_, let context):
            kind = "valueNotFound"
            path = context.codingPath.map(\.stringValue)
        @unknown default:
            break
        }
        r.record("\(label).error", kind)
        r.record("\(label).path", path)
    } catch {
        r.record("\(label).error", "notDecodingError")
    }
}

func probe_Foundation_TimeZone_json_decode_autoupdating(_ r: Recorder) {
    decodeZone(r, "flagOnly", #"{"autoupdating":true}"#)
    decodeZone(r, "flagTrue", #"{"identifier":"Asia/Tokyo","autoupdating":true}"#)
    decodeZone(r, "flagFalse", #"{"identifier":"Asia/Tokyo","autoupdating":false}"#)
}

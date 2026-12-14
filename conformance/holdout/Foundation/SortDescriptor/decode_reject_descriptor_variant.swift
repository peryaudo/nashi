// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Entry: NSObject {
    @objc dynamic var key: Int = 0
    @objc dynamic var text: String = ""
    @objc dynamic var optionalText: String? = nil

    init(_ text: String = "", key: Int = 0) {
        self.text = text
        self.key = key
    }
}

private func decode<T: Decodable>(_ type: T.Type, _ json: String) -> String {
    do {
        _ = try JSONDecoder().decode(type, from: Data(json.utf8))
        return "accepted"
    } catch DecodingError.dataCorrupted {
        return "dataCorrupted"
    } catch DecodingError.typeMismatch {
        return "typeMismatch"
    } catch DecodingError.keyNotFound {
        return "keyNotFound"
    } catch DecodingError.valueNotFound {
        return "valueNotFound"
    } catch {
        return "other error"
    }
}

func probe_Foundation_SortDescriptor_decode_reject_descriptor_variant(_ r: Recorder) {
    let original = SortDescriptor(\Entry.key)
    do {
        let data = try JSONEncoder().encode(original)
        if var object = try JSONSerialization.jsonObject(with: data) as? [String: Any],
           var comparison = object["comparison"] as? [String: Any] {
            comparison["rawValue"] = 3
            object["comparison"] = comparison
            let changed = try JSONSerialization.data(withJSONObject: object)
            r.record("decode", decode(SortDescriptor<Entry>.self, String(decoding: changed, as: UTF8.self)))
        } else {
            r.record("decode", "comparison missing")
        }
    } catch {
        r.record("decode", "fixture error")
    }
}

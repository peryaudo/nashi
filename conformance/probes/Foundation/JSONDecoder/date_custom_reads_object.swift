// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_custom_reads_object(_ r: Recorder) {
    struct Parts: Decodable {
        var day: Int
        var hour: Int
    }
    func attempt(_ body: () throws -> Any) -> Any {
        func path(_ context: DecodingError.Context) -> String {
            "[" + context.codingPath.map { $0.stringValue }.joined(separator: "/") + "]"
        }
        do {
            return try body()
        } catch DecodingError.keyNotFound(let key, let context) {
            return "keyNotFound " + key.stringValue + " " + path(context)
        } catch DecodingError.typeMismatch(let type, let context) {
            return "typeMismatch " + String(describing: type) + " " + path(context)
        } catch DecodingError.valueNotFound(let type, let context) {
            return "valueNotFound " + String(describing: type) + " " + path(context)
        } catch DecodingError.dataCorrupted(let context) {
            return "dataCorrupted " + path(context)
        } catch {
            return "other error " + String(describing: type(of: error))
        }
    }
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .custom { decoder in
        let parts = try Parts(from: decoder)
        return Date(timeIntervalSince1970: Double(parts.day * 86400 + parts.hour * 3600))
    }
    let json = #"[{"day": 2, "hour": 3}]"#
    r.record("outcome", attempt {
        let value = try decoder.decode([Date].self, from: Data(json.utf8))
        return value.map { $0.timeIntervalSince1970 }
    })
}

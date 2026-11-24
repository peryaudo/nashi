// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_userInfo_visible_in_nested_values(_ r: Recorder) {
    struct Reader: Decodable {
        var seen: String
        init(from decoder: any Decoder) throws {
            let key = CodingUserInfoKey(rawValue: "mode")!
            seen = (decoder.userInfo[key] as? String) ?? "<none>"
        }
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
    decoder.userInfo[CodingUserInfoKey(rawValue: "mode")!] = "deep"
    let json = #"{"list": [{"inner": 0}]}"#
    r.record("outcome", attempt {
        let value = try decoder.decode([String: [[String: Reader]]].self, from: Data(json.utf8))
        return value["list"]?[0]["inner"]?.seen ?? "<missing>"
    })
}

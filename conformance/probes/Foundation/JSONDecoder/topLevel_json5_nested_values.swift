// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_topLevel_json5_nested_values(_ r: Recorder) {
    struct Holder: Decodable {
        var list: [Int]
        var inner: [String: Int]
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
    decoder.assumesTopLevelDictionary = true
    decoder.allowsJSON5 = true
    let json = #"list: [1, 2], inner: {deep: 3}"#
    r.record("outcome", attempt {
        let value = try decoder.decode(Holder.self, from: Data(json.utf8))
        return [value.list.count, value.inner["deep"] ?? -1]
    })
}

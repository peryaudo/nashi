// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_key_snake_nested_levels(_ r: Recorder) {
    struct Inner: Decodable {
        var innerValue: Int
    }
    struct Outer: Decodable {
        var outerValue: Inner
        var itemList: [Inner]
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
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let json = #"{"outer_value": {"inner_value": 3}, "item_list": [{"inner_value": 4}]}"#
    r.record("outcome", attempt {
        let value = try decoder.decode(Outer.self, from: Data(json.utf8))
        return [value.outerValue.innerValue, value.itemList[0].innerValue]
    })
}

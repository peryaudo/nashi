// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_decode_nested_struct(_ r: Recorder) {
    struct Item: Decodable {
        var name: String
        var count: Int
    }
    struct Outer: Decodable {
        var label: String
        var inner: Item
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
    let json = #"{"label": "box", "inner": {"name": "nut", "count": 2}}"#
    r.record("outcome", attempt {
        let value = try decoder.decode(Outer.self, from: Data(json.utf8))
        return [value.label, value.inner.name, value.inner.count] as [Any]
    })
}

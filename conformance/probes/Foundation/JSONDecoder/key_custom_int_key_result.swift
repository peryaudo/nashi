// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_key_custom_int_key_result(_ r: Recorder) {
    struct AnyKey: CodingKey {
        var stringValue: String
        var intValue: Int?
        init?(stringValue: String) {
            self.stringValue = stringValue
            self.intValue = nil
        }
        init?(intValue: Int) {
            self.stringValue = String(intValue)
            self.intValue = intValue
        }
    }
    struct Keys: Decodable {
        var names: [String]
        init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: AnyKey.self)
            names = container.allKeys.map { $0.stringValue + " " + String($0.intValue ?? -1) }.sorted()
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
    decoder.keyDecodingStrategy = .custom { keys in
        AnyKey(intValue: keys[keys.count - 1].stringValue.count)!
    }
    let json = #"{"one": "a", "two": "b"}"#
    r.record("outcome", attempt {
        let value = try decoder.decode(Keys.self, from: Data(json.utf8))
        return value.names
    })
}

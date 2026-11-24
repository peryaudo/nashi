// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_configuration_value_nested_through_container(_ r: Recorder) {
    struct Scaled: DecodableWithConfiguration {
        var amount: Int
        enum CodingKeys: String, CodingKey {
            case amount
        }
        init(from decoder: any Decoder, configuration: Int) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            amount = try container.decode(Int.self, forKey: .amount) * configuration
        }
    }
    struct Triple: DecodingConfigurationProviding {
        static var decodingConfiguration: Int { 3 }
    }
    struct Group: DecodableWithConfiguration {
        var amounts: [Int]
        enum CodingKeys: String, CodingKey {
            case parts
        }
        init(from decoder: any Decoder, configuration: Int) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            var parts = try container.nestedUnkeyedContainer(forKey: .parts)
            amounts = []
            while !parts.isAtEnd {
                amounts.append(try parts.decode(Scaled.self, configuration: configuration).amount)
            }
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
    let json = #"{"parts": [{"amount": 1}, {"amount": 2}]}"#
    r.record("outcome", attempt {
        let value = try decoder.decode(Group.self, from: Data(json.utf8), configuration: 10)
        return value.amounts
    })
}

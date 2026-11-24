// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_configuration_provider_uses_strategies(_ r: Recorder) {
    struct Stamped: DecodableWithConfiguration {
        var seconds: Double
        enum CodingKeys: String, CodingKey {
            case createdAt
        }
        init(from decoder: any Decoder, configuration: Double) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            seconds = try container.decode(Date.self, forKey: .createdAt).timeIntervalSince1970 + configuration
        }
    }
    struct Shift: DecodingConfigurationProviding {
        static var decodingConfiguration: Double { 0.5 }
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
    decoder.dateDecodingStrategy = .millisecondsSince1970
    let json = #"{"created_at": 2000}"#
    r.record("outcome", attempt {
        let value = try decoder.decode(Stamped.self, from: Data(json.utf8), configuration: Shift.self)
        return value.seconds
    })
}

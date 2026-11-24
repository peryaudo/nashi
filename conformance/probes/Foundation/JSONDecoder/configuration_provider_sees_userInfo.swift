// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_configuration_provider_sees_userInfo(_ r: Recorder) {
    struct Tagged: DecodableWithConfiguration {
        var text: String
        init(from decoder: any Decoder, configuration: String) throws {
            let mode = (decoder.userInfo[CodingUserInfoKey(rawValue: "mode")!] as? String) ?? "<none>"
            text = configuration + " " + mode + " " + String(decoder.codingPath.count)
        }
    }
    struct Fixed: DecodingConfigurationProviding {
        static var decodingConfiguration: String { "fixed" }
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
    decoder.userInfo[CodingUserInfoKey(rawValue: "mode")!] = "m"
    let json = #"0"#
    r.record("outcome", attempt {
        let value = try decoder.decode(Tagged.self, from: Data(json.utf8), configuration: Fixed.self)
        return value.text
    })
}

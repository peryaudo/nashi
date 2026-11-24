// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_strategy_in_manual_container_decode(_ r: Recorder) {
    struct Manual: Decodable {
        var at: Date
        enum CodingKeys: String, CodingKey {
            case at
        }
        init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            at = try container.decode(Date.self, forKey: .at)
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
    decoder.dateDecodingStrategy = .secondsSince1970
    let json = #"{"at": 60}"#
    r.record("outcome", attempt {
        let value = try decoder.decode(Manual.self, from: Data(json.utf8))
        return value.at.timeIntervalSince1970
    })
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_custom_changes_strategy_during_decode(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        var decoder: JSONDecoder?
    }
    let box = Box()
    let decoder = JSONDecoder()
    box.decoder = decoder
    decoder.dateDecodingStrategy = .custom { inner in
        box.decoder?.dateDecodingStrategy = .secondsSince1970
        return Date(timeIntervalSince1970: try inner.singleValueContainer().decode(Double.self) * 2)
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
    r.record("outcome", attempt {
        let value = try decoder.decode([Date].self, from: Data("[10, 20]".utf8))
        return value.map { $0.timeIntervalSince1970 }
    })
    box.decoder = nil
}

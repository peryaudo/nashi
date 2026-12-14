// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_coding_current_discriminator_foreign_identifier_other(_ r: Recorder) {
    let identifier = "ja_JP"
    let data = Data(#"{"identifier":"ja_JP","current":1}"#.utf8)
    do {
        let decoded = try JSONDecoder().decode(Locale.self, from: data)
        r.record("identifier", decoded.identifier)
        r.record("equalsPayloadLocale", decoded == Locale(identifier: identifier))
        r.record("equalsCurrent", decoded == Locale.current)
        r.record("equalsAutoupdatingCurrent", decoded == Locale.autoupdatingCurrent)
    } catch let error as DecodingError {
        switch error {
        case .valueNotFound(_, let context):
            r.record("error", "valueNotFound")
            r.record("path", context.codingPath.map { $0.stringValue })
        case .typeMismatch(_, let context):
            r.record("error", "typeMismatch")
            r.record("path", context.codingPath.map { $0.stringValue })
        case .dataCorrupted(let context):
            r.record("error", "dataCorrupted")
            r.record("path", context.codingPath.map { $0.stringValue })
        default:
            r.record("error", "otherDecodingError")
        }
    } catch {
        r.record("error", "otherError")
    }
}

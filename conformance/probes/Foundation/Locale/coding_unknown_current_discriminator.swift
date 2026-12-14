// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_coding_unknown_current_discriminator(_ r: Recorder) {
    let data = Data(#"{"identifier":"fr_FR","current":3}"#.utf8)
    do {
        let decoded = try JSONDecoder().decode(Locale.self, from: data)
        r.record("identifier", decoded.identifier)
        r.record("isFixed", decoded == Locale(identifier: "fr_FR"))
        r.record("isCurrent", decoded == Locale.current)
        r.record("isAutoupdating", decoded == Locale.autoupdatingCurrent)
    } catch let error as DecodingError {
        switch error {
        case .dataCorrupted(let context):
            r.record("error", "dataCorrupted")
            r.record("path", context.codingPath.map { $0.stringValue })
        case .typeMismatch(_, let context):
            r.record("error", "typeMismatch")
            r.record("path", context.codingPath.map { $0.stringValue })
        default:
            r.record("error", "otherDecodingError")
        }
    } catch {
        r.record("error", "otherError")
    }
}

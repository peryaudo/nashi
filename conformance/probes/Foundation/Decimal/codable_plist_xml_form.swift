// SPDX-License-Identifier: Apache-2.0
// The XML property list of an array holding 1.5 (U10).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_codable_plist_xml_form(_ r: Recorder) {
    let e = PropertyListEncoder()
    e.outputFormat = .xml
    do {
        let data = try e.encode([dec("1.5")])
        r.record("xml", String(decoding: data, as: UTF8.self))
    } catch {
        r.record("threw", String(describing: type(of: error)))
    }
}

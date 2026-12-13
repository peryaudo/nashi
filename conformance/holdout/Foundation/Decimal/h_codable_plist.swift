// SPDX-License-Identifier: Apache-2.0
// Other values through a property list.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_codable_plist(_ r: Recorder) {
    let values = [dec("-0.000007"), dec("4000"), dec("123456789.987654321")]
    do {
        let e = PropertyListEncoder()
        e.outputFormat = .xml
        let data = try e.encode(values)
        r.record("xml", String(decoding: data, as: UTF8.self))
        let decoded = try PropertyListDecoder().decode([Decimal].self, from: data)
        r.record("decoded", decoded.map { $0.description })
    } catch {
        r.record("threw", String(describing: type(of: error)))
    }
}

// SPDX-License-Identifier: Apache-2.0
// Values through a binary property list and back (U10).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_codable_plist_round_trip(_ r: Recorder) {
    let values = [dec("1.5"), dec("-12345678901234567890.000000001"), Decimal(0), Decimal.nan, Decimal.greatestFiniteMagnitude]
    do {
        let e = PropertyListEncoder()
        e.outputFormat = .binary
        let decoded = try PropertyListDecoder().decode([Decimal].self, from: try e.encode(values))
        r.record("decoded", decoded.map { $0.description })
        r.record("exponents", decoded.map { $0.exponent })
    } catch {
        r.record("threw", String(describing: type(of: error)))
    }
}

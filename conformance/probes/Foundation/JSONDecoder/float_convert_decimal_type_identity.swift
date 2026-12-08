// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_float_convert_decimal_type_identity(_ r: Recorder) {
    let decoder = JSONDecoder()
    decoder.nonConformingFloatDecodingStrategy = .convertFromString(positiveInfinity: "inf", negativeInfinity: "-inf", nan: "nan")
    var recorded: [Any] = ["decoded"]
    do {
        _ = try decoder.decode([Decimal].self, from: Data(#"["inf"]"#.utf8))
    } catch DecodingError.typeMismatch(let type, _) {
        recorded = ["typeMismatch", type == Decimal.self, String(describing: Decimal.self), String(reflecting: Decimal.self)]
    } catch {
        recorded = ["other error"]
    }
    r.record("outcome", recorded)
}

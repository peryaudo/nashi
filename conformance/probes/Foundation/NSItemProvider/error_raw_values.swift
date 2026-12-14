// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_error_raw_values(_ r: Recorder) {
    let cases: [NSItemProvider.ErrorCode] = [.unknownError, .itemUnavailableError, .unexpectedValueClassError, .unavailableCoercionError]
    let raw = cases.map { $0.rawValue }
    r.record("raw", raw)
    r.record("round_trip", raw.map { NSItemProvider.ErrorCode(rawValue: $0)?.rawValue })
    r.record("zero", NSItemProvider.ErrorCode(rawValue: 0)?.rawValue)
}

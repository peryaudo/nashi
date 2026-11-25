// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_shortStandaloneQuarterSymbols(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, [String]?> = \DateFormatter.shortStandaloneQuarterSymbols
    // Builds only when the property is implicitly unwrapped: a plain optional needs an unwrap here.
    let unwrapped: (DateFormatter) -> [String] = { $0.shortStandaloneQuarterSymbols }
    _ = (path, unwrapped)
    r.record("compiled", true)
}

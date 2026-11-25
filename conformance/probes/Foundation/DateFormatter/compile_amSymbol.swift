// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_amSymbol(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, String?> = \DateFormatter.amSymbol
    // Builds only when the property is implicitly unwrapped: a plain optional needs an unwrap here.
    let unwrapped: (DateFormatter) -> String = { $0.amSymbol }
    _ = (path, unwrapped)
    r.record("compiled", true)
}

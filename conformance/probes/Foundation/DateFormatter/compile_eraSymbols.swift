// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_eraSymbols(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, [String]?> = \DateFormatter.eraSymbols
    _ = path
    r.record("compiled", true)
}

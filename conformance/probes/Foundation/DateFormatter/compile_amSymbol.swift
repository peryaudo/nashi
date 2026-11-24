// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_amSymbol(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, String?> = \DateFormatter.amSymbol
    _ = path
    r.record("compiled", true)
}

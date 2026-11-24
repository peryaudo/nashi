// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_pmSymbol(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, String?> = \DateFormatter.pmSymbol
    _ = path
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_usesGroupingSeparator(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, Bool> = \NumberFormatter.usesGroupingSeparator
    _ = path
    r.record("compiled", true)
}

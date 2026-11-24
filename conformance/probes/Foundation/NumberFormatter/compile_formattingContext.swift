// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_formattingContext(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, Formatter.Context> = \NumberFormatter.formattingContext
    _ = path
    r.record("compiled", true)
}

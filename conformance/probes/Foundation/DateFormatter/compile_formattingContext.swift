// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_formattingContext(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, Formatter.Context> = \DateFormatter.formattingContext
    _ = path
    r.record("compiled", true)
}

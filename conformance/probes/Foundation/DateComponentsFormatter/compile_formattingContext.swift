// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_formattingContext(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateComponentsFormatter, Formatter.Context> = \DateComponentsFormatter.formattingContext
    _ = path
    r.record("compiled", true)
}

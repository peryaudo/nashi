// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_case_Formatter_Context_beginningOfSentence(_ r: Recorder) {
    let value: Formatter.Context = Formatter.Context.beginningOfSentence
    _ = value
    r.record("compiled", true)
}

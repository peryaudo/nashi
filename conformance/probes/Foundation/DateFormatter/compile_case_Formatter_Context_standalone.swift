// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_case_Formatter_Context_standalone(_ r: Recorder) {
    let value: Formatter.Context = Formatter.Context.standalone
    _ = value
    r.record("compiled", true)
}

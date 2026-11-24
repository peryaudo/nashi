// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_type_Formatter_Context(_ r: Recorder) {
    let type: Formatter.Context.Type = Formatter.Context.self
    _ = type
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_Formatter_Context_rawValue(_ r: Recorder) {
    let path: KeyPath<Formatter.Context, Int> = \Formatter.Context.rawValue
    _ = path
    r.record("compiled", true)
}

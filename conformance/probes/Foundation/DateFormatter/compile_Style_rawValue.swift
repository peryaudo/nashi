// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_Style_rawValue(_ r: Recorder) {
    let path: KeyPath<DateFormatter.Style, UInt> = \DateFormatter.Style.rawValue
    _ = path
    r.record("compiled", true)
}

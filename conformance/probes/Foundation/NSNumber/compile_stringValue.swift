// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_stringValue(_ r: Recorder) {
    let path: KeyPath<NSNumber, String> = \NSNumber.stringValue
    _ = path
    r.record("compiled", true)
}

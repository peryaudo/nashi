// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_struct__NSRange(_ r: Recorder) {
    let type: _NSRange.Type = _NSRange.self
    _ = type
    r.record("compiled", true)
}

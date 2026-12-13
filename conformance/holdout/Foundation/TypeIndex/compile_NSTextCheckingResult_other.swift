// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSTextCheckingResult_other(_ r: Recorder) {
    r.record("name", String(describing: NSTextCheckingResult.self))
}

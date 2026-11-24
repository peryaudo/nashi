// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_groupingSize(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, Int> = \NumberFormatter.groupingSize
    _ = path
    r.record("compiled", true)
}

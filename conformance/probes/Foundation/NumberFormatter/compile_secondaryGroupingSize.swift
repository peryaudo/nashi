// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_secondaryGroupingSize(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, Int> = \NumberFormatter.secondaryGroupingSize
    _ = path
    r.record("compiled", true)
}

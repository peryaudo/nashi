// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_maximum(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, NSNumber?> = \NumberFormatter.maximum
    _ = path
    r.record("compiled", true)
}

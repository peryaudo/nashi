// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_minimumGroupingDigits(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        let path: ReferenceWritableKeyPath<NumberFormatter, Int> = \NumberFormatter.minimumGroupingDigits
        _ = path
    }
    r.record("compiled", true)
}

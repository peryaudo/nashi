// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.options.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_options(_ r: Recorder) {
    let path: KeyPath<NSRegularExpression, NSRegularExpression.Options> = \NSRegularExpression.options
    _ = path
    r.record("compiled", true)
}

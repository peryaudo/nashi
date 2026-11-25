// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_formatOptions(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<ISO8601DateFormatter, ISO8601DateFormatter.Options> = \ISO8601DateFormatter.formatOptions
    _ = path
    r.record("compiled", true)
}

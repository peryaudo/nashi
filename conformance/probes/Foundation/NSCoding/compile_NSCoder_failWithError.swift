// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.failWithError(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_failWithError(_ r: Recorder) {
    let f: (NSCoder) -> (any Error) -> Void = NSCoder.failWithError(_:)
    _ = f
    r.record("compiled", true)
}

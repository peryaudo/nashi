// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.version(forClassName:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_version_forClassName(_ r: Recorder) {
    let f: (NSCoder) -> (String) -> Int = NSCoder.version(forClassName:)
    _ = f
    r.record("compiled", true)
}

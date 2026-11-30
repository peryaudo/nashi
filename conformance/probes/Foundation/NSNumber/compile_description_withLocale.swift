// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_description_withLocale(_ r: Recorder) {
    let f: (NSNumber) -> (Any?) -> String = NSNumber.description(withLocale:)
    _ = f
    r.record("compiled", true)
}

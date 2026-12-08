// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.description in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_description_other(_ r: Recorder) {
    let f: KeyPath<NSDate, String> = \NSDate.description
    _ = f
    r.record("compiled", true)
}

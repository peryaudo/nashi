// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.enumerateKeysAndObjects(options:using:) and its default options, in another form than the public probe compile_NSDictionary_enumerateKeysAndObjects_options_using.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_enumerateKeysAndObjects_options_using_other(_ r: Recorder) {
    let f: (NSDictionary) -> Void = { $0.enumerateKeysAndObjects(options: [.concurrent], using: { _, _, stop in stop.pointee = true }) }
    _ = f
    r.record("compiled", true)
}

// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.archiveRootObject(_:toFile:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_archiveRootObject_toFile(_ r: Recorder) {
    let f: (Any, String) -> Bool = NSKeyedArchiver.archiveRootObject(_:toFile:)
    _ = f
    r.record("compiled", true)
}

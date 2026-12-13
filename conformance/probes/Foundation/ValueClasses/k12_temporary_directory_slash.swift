// SPDX-License-Identifier: Apache-2.0
// K12: NSTemporaryDirectory() ends with a slash or not (N22).
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k12_temporary_directory_slash(_ r: Recorder) {
    let p = NSTemporaryDirectory()
    r.record("has_suffix_slash", p.hasSuffix("/"))
    r.record("non_empty", !p.isEmpty)
}

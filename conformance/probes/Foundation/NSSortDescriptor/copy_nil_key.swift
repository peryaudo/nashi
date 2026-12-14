// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_copy_nil_key(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: nil, ascending: true)
    guard let copy = descriptor.copy(with: nil) as? NSSortDescriptor else {
        r.record("is_descriptor", false)
        return
    }
    r.record("is_descriptor", true)
    r.record("identical", copy === descriptor)
    r.record("equal", copy.isEqual(descriptor))
    r.record("key_path_matches", copy.keyPath == descriptor.keyPath)
}

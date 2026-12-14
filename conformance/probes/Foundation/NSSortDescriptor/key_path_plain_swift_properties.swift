// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct Row { let score: Int }

func probe_Foundation_NSSortDescriptor_key_path_plain_swift_properties(_ r: Recorder) {
    let descriptor = NSSortDescriptor(keyPath: \Row.score, ascending: true)
    r.record("key", descriptor.key)
    r.record("key_path_matches", descriptor.keyPath == \Row.score)
}

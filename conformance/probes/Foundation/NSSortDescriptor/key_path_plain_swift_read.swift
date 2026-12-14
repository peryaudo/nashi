// SPDX-License-Identifier: Apache-2.0
import ProbeKit

private struct Row { let score: Int }

func probe_Foundation_NSSortDescriptor_key_path_plain_swift_read(_ r: Recorder) {
    let row = Row(score: 4)
    r.record("score", row[keyPath: \Row.score])
}

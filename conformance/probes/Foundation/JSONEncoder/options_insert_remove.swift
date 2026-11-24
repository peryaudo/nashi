// SPDX-License-Identifier: Apache-2.0
// insert and remove report what they did.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_insert_remove(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    var f: F = [.sortedKeys]
    let first = f.insert(.prettyPrinted)
    let second = f.insert(.prettyPrinted)
    let removed = f.remove(.sortedKeys)
    let removedAgain = f.remove(.sortedKeys)
    r.record("firstInserted", first.inserted)
    r.record("secondInserted", second.inserted)
    r.record("removed", removed == .sortedKeys)
    r.record("removedAgainIsNil", removedAgain == nil)
    r.record("left", f == .prettyPrinted)
}

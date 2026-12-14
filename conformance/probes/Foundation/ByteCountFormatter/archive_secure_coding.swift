// SPDX-License-Identifier: Apache-2.0
// Whether a formatter can be archived when secure coding is required.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_archive_secure_coding(_ r: Recorder) {
    let original = ByteCountFormatter()
    original.countStyle = .decimal
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        r.record("archived", false)
    }
}

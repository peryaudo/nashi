// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_url_trash_precondition(_ r: Recorder) {
    let manager = FileManager.default
    let trash = manager.urls(for: .trashDirectory, in: .userDomainMask)
    let caches = manager.urls(for: .cachesDirectory, in: .userDomainMask)
    r.record("hasUserTrash", !trash.isEmpty)
    r.record("hasUserCaches", !caches.isEmpty)

    guard let first = trash.first else { return }
    r.record("matchesFirstUserTrash", URL.trashDirectory == first)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_url_home_parent(_ r: Recorder) {
    let parent = URL.homeDirectory.deletingLastPathComponent().path
    let suffix = parent.split(separator: "/").suffix(3).map { component in
        let name = String(component)
        return UUID(uuidString: name) == nil ? name : "<UUID>"
    }
    r.record("parent", suffix.joined(separator: "/"))
}

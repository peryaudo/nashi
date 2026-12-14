// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_full_user_name(_ r: Recorder) {
    let name = NSFullUserName()
    r.record("empty", name.isEmpty)
    r.record("mobile", name == "mobile")
    r.record("root", name == "root")
}

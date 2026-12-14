// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_user_name(_ r: Recorder) {
    let name = NSUserName()
    r.record("empty", name.isEmpty)
    r.record("mobile", name == "mobile")
    r.record("root", name == "root")
}

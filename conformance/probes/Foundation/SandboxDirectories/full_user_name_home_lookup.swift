// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_full_user_name_home_lookup(_ r: Recorder) {
    r.record("hasHome", NSHomeDirectoryForUser(NSFullUserName()) != nil)
}

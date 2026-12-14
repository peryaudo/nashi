// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_full_user_name_repeat(_ r: Recorder) {
    r.record("same", NSFullUserName() == NSFullUserName())
}

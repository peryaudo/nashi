// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_openstep_root_home(_ r: Recorder) {
    r.record("equalsHome", NSOpenStepRootDirectory() == NSHomeDirectory())
}

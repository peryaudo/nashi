// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_compile_URL_init_for_in_appropriateFor_create(_ r: Recorder) {
    let _: (FileManager.SearchPathDirectory, FileManager.SearchPathDomainMask, URL?, Bool) throws -> URL = URL.init(for:in:appropriateFor:create:)
    r.record("compiled", true)
}

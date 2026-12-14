// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_init_user(_ r: Recorder) {
    // The iOS compiler directs callers of init(user:) to init().
    let defaults = UserDefaults()
    r.record("isStandardObject", defaults === UserDefaults.standard)
}

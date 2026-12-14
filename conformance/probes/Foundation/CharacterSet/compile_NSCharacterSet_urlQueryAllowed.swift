// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_urlQueryAllowed(_ r: Recorder) {
    let _: CharacterSet = NSCharacterSet.urlQueryAllowed
    r.record("compiles", true)
}

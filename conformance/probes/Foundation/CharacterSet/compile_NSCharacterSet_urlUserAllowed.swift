// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_urlUserAllowed(_ r: Recorder) {
    let _: CharacterSet = NSCharacterSet.urlUserAllowed
    r.record("compiles", true)
}

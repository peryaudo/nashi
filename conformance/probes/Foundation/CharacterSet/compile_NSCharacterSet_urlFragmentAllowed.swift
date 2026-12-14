// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_urlFragmentAllowed(_ r: Recorder) {
    let _: CharacterSet = NSCharacterSet.urlFragmentAllowed
    r.record("compiles", true)
}

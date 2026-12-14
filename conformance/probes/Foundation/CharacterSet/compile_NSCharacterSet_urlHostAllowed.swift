// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_urlHostAllowed(_ r: Recorder) {
    let _: CharacterSet = NSCharacterSet.urlHostAllowed
    r.record("compiles", true)
}

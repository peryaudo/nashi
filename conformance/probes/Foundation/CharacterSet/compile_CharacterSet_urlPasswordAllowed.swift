// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_urlPasswordAllowed(_ r: Recorder) {
    let _: CharacterSet = CharacterSet.urlPasswordAllowed
    r.record("compiles", true)
}

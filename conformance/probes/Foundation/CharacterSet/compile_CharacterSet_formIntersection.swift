// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_formIntersection(_ r: Recorder) {
    let _: (inout CharacterSet, CharacterSet) -> Void = { receiver, value in receiver.formIntersection(value) }
    r.record("compiles", true)
}

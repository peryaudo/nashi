// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_formIntersection_with(_ r: Recorder) {
    let _: (NSMutableCharacterSet, CharacterSet) -> Void = { receiver, value in receiver.formIntersection(with: value) }
    r.record("compiles", true)
}

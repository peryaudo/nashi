// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_hasMemberInPlane(_ r: Recorder) {
    let _: (NSCharacterSet, UInt8) -> Bool = { receiver, value in receiver.hasMemberInPlane(value) }
    r.record("compiles", true)
}

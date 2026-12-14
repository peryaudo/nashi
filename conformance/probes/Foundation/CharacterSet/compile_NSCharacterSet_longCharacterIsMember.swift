// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_longCharacterIsMember(_ r: Recorder) {
    let _: (NSCharacterSet, UInt32) -> Bool = { receiver, value in receiver.longCharacterIsMember(value) }
    r.record("compiles", true)
}

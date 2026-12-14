// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_characterIsMember(_ r: Recorder) {
    let _: (NSCharacterSet, unichar) -> Bool = { receiver, value in receiver.characterIsMember(value) }
    r.record("compiles", true)
}

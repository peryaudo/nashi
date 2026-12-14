// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_surrogate_membership(_ r: Recorder) {
    let set = NSCharacterSet(charactersIn: "\u{1F600}")
    r.record("high", set.characterIsMember(0xD83D))
    r.record("low", set.characterIsMember(0xDE00))
    r.record("scalar", set.longCharacterIsMember(0x1F600))
}

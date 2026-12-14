// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_init_range_nsrange(_ r: Recorder) {
    let _: (NSRange) -> NSMutableCharacterSet = { value in NSMutableCharacterSet(range: value) }
    r.record("compiles", true)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_init_characters_length(_ r: Recorder) {
    let f: (UnsafePointer<unichar>, Int) -> NSString = NSString.init(characters:length:)
    _ = f
    r.record("compiled", true)
}

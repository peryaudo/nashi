// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_bytes_other_sequences(_ r: Recorder) {
    let all: [UInt8] = [0x00, 0x41, 0x42, 0x00]
    let slice: ArraySlice<UInt8> = all[1...2]
    r.record("fromSlice", String(bytes: slice, encoding: .ascii))
    r.record("fromData", String(bytes: Data([0x43, 0x44]), encoding: .ascii))
    r.record("fromUTF8View", String(bytes: "caf\u{E9}".utf8, encoding: .utf8) == "caf\u{E9}")
}

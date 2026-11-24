// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_single_byte(_ r: Recorder) {
    r.record("ascii", "abc".maximumLengthOfBytes(using: .ascii))
    r.record("latin1", "abc".maximumLengthOfBytes(using: .isoLatin1))
}

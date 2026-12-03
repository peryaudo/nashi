// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e1_raw_value_init_latin1_h(_ r: Recorder) {
    r.record("equal", String.Encoding(rawValue: NSISOLatin1StringEncoding) == .isoLatin1)
}

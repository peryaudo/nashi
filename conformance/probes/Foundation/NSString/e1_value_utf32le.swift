// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e1_value_utf32le(_ r: Recorder) {
    r.record("value", Int(NSUTF32LittleEndianStringEncoding))
}

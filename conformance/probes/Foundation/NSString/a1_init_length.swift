// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a1_init_length(_ r: Recorder) {
    r.record("length", NSString().length)
}

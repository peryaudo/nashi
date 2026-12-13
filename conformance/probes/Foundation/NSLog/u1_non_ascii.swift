// SPDX-License-Identifier: Apache-2.0
// U1: non-ASCII text in the format.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_non_ascii(_ r: Recorder) {
    NSLog("non-ASCII é 日本 😀")
    r.record("returned", true)
}

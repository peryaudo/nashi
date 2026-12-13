// SPDX-License-Identifier: Apache-2.0
// R8: NSStringFromSelector of NSSelectorFromString("").
import Foundation
import ProbeKit

func probe_Foundation_NSObject_r8_empty_selector(_ r: Recorder) {
    r.record("name", NSStringFromSelector(NSSelectorFromString("")))
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_nsvalue_cgrectvalue_selector(_ r: Recorder) {
    r.record("getter", NSStringFromSelector(#selector(getter: NSValue.cgRectValue)))
}

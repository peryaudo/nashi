// SPDX-License-Identifier: Apache-2.0
// T8: customMirror of an empty dictionary: the number of children.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_t8_mirror_empty(_ r: Recorder) {
    r.record("children", NSDictionary().customMirror.children.count)
}

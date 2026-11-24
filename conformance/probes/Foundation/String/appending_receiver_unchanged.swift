// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_appending_receiver_unchanged(_ r: Recorder) {
    let original = "abc"
    let longer = original.appending("def")
    r.record("original", original)
    r.record("longer", longer)
}

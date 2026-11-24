// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_isDirectory_true_other(_ r: Recorder) {
    let u = URL(fileURLWithPath: "/probe/x/y", isDirectory: true)
    r.record("absoluteString", u.absoluteString)
}

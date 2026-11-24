// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_isDirectory_question_mark_other(_ r: Recorder) {
    let u = URL(fileURLWithPath: "/probe/q?r=1", isDirectory: true)
    r.record("absoluteString", u.absoluteString)
}

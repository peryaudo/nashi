// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_infer_trailing_slash_other(_ r: Recorder) {
    let u = URL(filePath: "/probe/x/y/", directoryHint: .inferFromPath)
    r.record("absoluteString", u.absoluteString)
}

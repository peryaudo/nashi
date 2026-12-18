// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_fileURL(_ r: Recorder) {
    let get: (Progress) -> URL? = { $0.fileURL }; _ = get
    let set: (Progress, URL?) -> Void = { $0.fileURL = $1 }; _ = set
    r.record("compiled", true)
}

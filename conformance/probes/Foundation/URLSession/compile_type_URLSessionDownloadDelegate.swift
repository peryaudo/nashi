// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSessionDownloadDelegate(_ r: Recorder) {
    let _: (any URLSessionDownloadDelegate).Type = (any URLSessionDownloadDelegate).self
    r.record("compiled", true)
}

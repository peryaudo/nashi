// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_appending_queryItems(_ r: Recorder) {
    let reference: (URL) -> ([URLQueryItem]) -> URL = URL.appending(queryItems:)
    _ = reference
    r.record("compiled", true)
}

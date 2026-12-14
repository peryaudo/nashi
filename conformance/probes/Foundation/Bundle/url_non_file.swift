// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_url_non_file(_ r: Recorder) {
    let input = URL(string: "https://example.com/x")!
    let bundle = Bundle(url: input)
    r.record("created", bundle != nil)
    r.record("bundleURLIsFile", bundle?.bundleURL.isFileURL)
}

// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_main_identity(_ r: Recorder) {
    let main = Bundle.main
    r.record("sameMain", main === Bundle.main)
    r.record("samePath", main === Bundle(path: main.bundlePath))
    r.record("sameURL", main === Bundle(url: main.bundleURL))
}

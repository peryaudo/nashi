// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_init_URL_resolvingAgainstBaseURL(_ r: Recorder) {
    let u = URL(string: "https://h/a")!
    let o = NSURLComponents(URL: u, resolvingAgainstBaseURL: true)
    r.record("compiled", o != nil)
}

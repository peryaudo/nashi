// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_subclass_super_init_designated(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    class SubInit: NSURLRequest {
        init(target: URL) {
            super.init(url: target, cachePolicy: .returnCacheDataDontLoad, timeoutInterval: 3)
        }
        required init?(coder: NSCoder) { super.init(coder: coder) }
    }
    let s = SubInit(target: u)
    r.record("policy", s.cachePolicy.rawValue)
    r.record("timeout", s.timeoutInterval)
    r.record("url", s.url?.absoluteString)
}

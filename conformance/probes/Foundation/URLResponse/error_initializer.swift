// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_initializer(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let inputs = [
        URLError(.cancelled),
        URLError(.timedOut, userInfo: [
            NSURLErrorFailingURLErrorKey: url,
            NSURLErrorFailingURLStringErrorKey: url.absoluteString,
            NSLocalizedDescriptionKey: "x",
        ]),
        URLError(URLError.Code(rawValue: 12345)),
    ]
    func info(_ values: [String: Any]) -> [String: [String]] {
        values.mapValues { value in
            if let url = value as? URL { return ["URL", url.absoluteString] }
            if let string = value as? String { return ["String", string] }
            return [String(describing: type(of: value))]
        }
    }
    r.record("domain", URLError.errorDomain)
    for (index, error) in inputs.enumerated() {
        r.record("case\(index)", [
            "code": error.code.rawValue, "errorCode": error.errorCode,
            "userInfo": info(error.userInfo), "errorUserInfo": info(error.errorUserInfo),
        ] as [String: Any])
    }
}

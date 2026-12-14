// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_content_type(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let types = [
        "text/html", "text/html; charset=UTF-8", #"Text/HTML;Charset="ISO-8859-1""#,
        "application/json;charset=utf-8;q=1", "text/plain; charset=", "text/plain; foo=bar",
        #""text/plain""#, #"text/plain\;x"#, ";charset=utf-8", "  text/css  ",
        #"multipart/form-data; boundary="a;b""#, "", "garbage",
    ]
    for (index, field) in types.enumerated() {
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["Content-Type": field])
        r.record("case\(index)", [response?.mimeType, response?.textEncodingName])
    }
}

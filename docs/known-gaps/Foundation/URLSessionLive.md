<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: Foundation/URLSessionLive

See [the memo](../../spec/Foundation/URLSessionLive.md). The area has no probes. Of loads that
reach a server the following is not covered.

- HTTP authentication: a 401 with `Basic`, `Digest`, `NTLM` or `Negotiate` traps when a delegate
  has a challenge method, and is otherwise delivered as the response. Proxy authentication.
- `SecTrust`: certificate pinning and accepting a certificate the check refuses. Client
  certificates, and -1205 and -1206.
- `connectionProxyDictionary` traps. The proxy variables of the environment are followed, as
  `libcurl` reads them.
- HTTP cache freshness and revalidation; `httpMaximumConnectionsPerHost`; connection reuse (each
  load opens its own).
- App Transport Security; the cellular, expensive and constrained access switches;
  `urlSession(_:task:didReceiveInformationalResponse:)`; resume data; background sessions.
- Synchronous remote reads (`Data(contentsOf:)`) are not sent to a server.
- Review finding open, not verified against the oracle: `Sources/Foundation/URLSession/SessionTransfer.swift`:253: countOfBytesExpectedToSend and totalBytesExpectedToSend of a live load whose body is a stream, or whose request carries its own Content-Length field, are not verified.
- Review finding open, not verified against the oracle: `Sources/Foundation/URLSession/SessionLive.swift`:334: expectedContentLength, countOfBytesExpectedToReceive and progress of a live response with a Content-Encoding (gzip and the like) are not verified.
- Review finding open, not verified against the oracle: `Sources/Foundation/Curl/shim.c`:111: URLSessionTask.error of a live load whose connect is given up by libcurl's own time limit, with request and resource timeouts longer than that limit, is not verified; it is reported as URLError -1 rather than -1001.
- Review finding open, not verified against the oracle: `Sources/Foundation/URLSession/SessionLive.swift`:27: The Authorization and Cookie fields after a live redirect whose Location writes the scheme's default port, or the same host in other letter case, are not verified; the target treats it as another origin and drops them.

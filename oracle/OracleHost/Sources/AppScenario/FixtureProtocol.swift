// SPDX-License-Identifier: Apache-2.0
import Foundation

@objc(NashiFixtureProtocol)
final class FixtureProtocol: URLProtocol {
    struct Fixture: Decodable {
        let method: String
        let url: String
        let file: String
        let contentType: String
    }

    private struct Manifest: Decodable {
        let fixtures: [Fixture]
    }

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "http" || request.url?.scheme == "https"
    }

    override class func canInit(with task: URLSessionTask) -> Bool {
        guard let request = task.currentRequest ?? task.originalRequest else { return false }
        return canInit(with: request)
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        do {
            let root = Bundle.main.bundleURL
            let manifest = try JSONDecoder().decode(Manifest.self,
                from: Data(contentsOf: root.appendingPathComponent("scenario.json")))
            guard let url = request.url,
                  let index = manifest.fixtures.firstIndex(where: {
                      $0.url == url.absoluteString && $0.method == request.httpMethod
                  }) else {
                let unmatched = ["method": request.httpMethod ?? "", "url": request.url?.absoluteString ?? ""]
                guard let exchange = ProcessInfo.processInfo.environment["NASHI_SCENARIO_EXCHANGE"] else {
                    throw URLError(.resourceUnavailable)
                }
                let path = URL(fileURLWithPath: exchange).appendingPathComponent("unmatched-\(UUID().uuidString).json")
                try JSONEncoder().encode(unmatched).write(to: path, options: .atomic)
                client?.urlProtocol(self, didFailWithError: URLError(.resourceUnavailable))
                return
            }
            let fixture = manifest.fixtures[index]
            let body = try Data(contentsOf: root.appendingPathComponent(fixture.file))
            guard let exchange = ProcessInfo.processInfo.environment["NASHI_SCENARIO_EXCHANGE"] else {
                throw URLError(.resourceUnavailable)
            }
            try Data().write(to: URL(fileURLWithPath: exchange).appendingPathComponent("served-\(index)"), options: .atomic)
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                headerFields: ["Content-Type": fixture.contentType])!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: body)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            FileHandle.standardError.write(Data("Scenario fixture could not be read: \(error)\n".utf8))
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

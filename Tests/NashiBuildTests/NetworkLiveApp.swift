// SPDX-License-Identifier: Apache-2.0
// The app of test_network_live.py. Its arguments are the mode and the servers' addresses, all
// on the loopback address. Every check ends the process when it fails.

import Foundation
import NashiRuntime

func check(_ condition: Bool, _ name: String, file: StaticString = #file, line: UInt = #line) {
    precondition(condition, "failed: \(name)", file: file, line: line)
}

func say(_ text: String) {
    print(text)
    fflush(stdout)
}

final class Log: @unchecked Sendable {
    private let lock = NSLock()
    private var entries: [String] = []
    func add(_ entry: String) { lock.lock(); entries.append(entry); lock.unlock() }
    var all: [String] { lock.lock(); defer { lock.unlock() }; return entries }
}

final class Recorder: NSObject, URLSessionDataDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    let log = Log()
    let done = DispatchSemaphore(value: 0)
    var refuseRedirects = false
    var reports: [(bytes: Int64, total: Int64)] = []
    var body = Data()
    var failure: (any Error)?

    func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64,
                    totalBytesSent: Int64, totalBytesExpectedToSend: Int64) {
        reports.append((bytesSent, totalBytesSent))
        if totalBytesSent == totalBytesExpectedToSend { log.add("sent \(totalBytesSent)") }
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping @Sendable (URLRequest?) -> Void) {
        log.add("redirect \(response.statusCode) \(request.url!.path)")
        completionHandler(refuseRedirects ? nil : request)
    }
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                    completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void) {
        log.add("response \((response as! HTTPURLResponse).statusCode)")
        completionHandler(.allow)
    }
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        if body.isEmpty { log.add("data") }
        body.append(data)
    }
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        body = try! Data(contentsOf: location)
        log.add("file")
    }
    func urlSession(_ session: URLSession, task: URLSessionTask,
                    needNewBodyStream completionHandler: @escaping @Sendable (InputStream?) -> Void) {
        completionHandler(InputStream(data: Data("streamed".utf8)))
    }
    func urlSession(_ session: URLSession, taskIsWaitingForConnectivity task: URLSessionTask) {
        say("waiting")
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        failure = error
        log.add("complete \((error as? URLError)?.code.rawValue ?? 0)")
        done.signal()
    }
    func wait() { done.wait() }
}

final class Trust: NSObject, URLSessionDelegate, @unchecked Sendable {
    let log = Log()
    let disposition: URLSession.AuthChallengeDisposition
    init(_ disposition: URLSession.AuthChallengeDisposition) { self.disposition = disposition }
    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge,
                    completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        log.add(challenge.protectionSpace.authenticationMethod)
        completionHandler(disposition, nil)
    }
}

final class Injected: URLProtocol, @unchecked Sendable {
    override class func canInit(with request: URLRequest) -> Bool { request.url?.path == "/injected" }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        client!.urlProtocol(self, didReceive: HTTPURLResponse(url: request.url!, statusCode: 299,
                                                              httpVersion: "HTTP/1.1", headerFields: [:])!,
                            cacheStoragePolicy: .notAllowed)
        client!.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

struct Echo: Decodable {
    let method: String
    let path: String
    let headers: [String: String]
    let body: String
}

let arguments = Array(CommandLine.arguments.dropFirst())
let mode = arguments[0]
let base = URL(string: arguments[1])!
func at(_ path: String) -> URL { URL(string: path, relativeTo: base)!.absoluteURL }
func request(_ path: String, _ method: String = "GET", body: Data? = nil) -> URLRequest {
    var request = URLRequest(url: at(path))
    request.httpMethod = method
    request.httpBody = body
    return request
}
func echo(_ data: Data) -> Echo { try! JSONDecoder().decode(Echo.self, from: data) }
func code(_ load: () async throws -> Void) async -> Int {
    do {
        try await load()
        return 0
    } catch {
        check((error as NSError).domain == NSURLErrorDomain, "domain of \(error)")
        return (error as NSError).code
    }
}
func fetchCode(_ session: URLSession, _ request: URLRequest) async -> Int {
    await code { _ = try await session.data(for: request) }
}
/// The code of a load that a limit of `limit` seconds ends: at its time on the machine's clock.
func limited(_ limit: Double, _ session: URLSession, _ request: URLRequest) async -> Int {
    // `DispatchTime.now()` is the session's clock where there is one.
    func machine() -> Double {
        var time = timespec()
        clock_gettime(CLOCK_MONOTONIC, &time)
        return Double(time.tv_sec) + Double(time.tv_nsec) / 1e9
    }
    let start = machine()
    let result = await fetchCode(session, request)
    let seconds = machine() - start
    // The server of a load that nothing ends gives up after 60 seconds.
    check(seconds >= limit && seconds < limit + 30, "a limit of \(limit) s ended after \(seconds) s")
    return result
}
/// The request and resource limits, which are the same with a session's clock and without.
func checkLimits() async {
    var impatient = request("/stall")
    impatient.timeoutInterval = 1
    check(await limited(1, ephemeral(), impatient) == -1001, "request's timeout")
    check(await limited(0.5, ephemeral { $0.timeoutIntervalForRequest = 0.5 }, request("/stall")) == -1001,
          "configured timeout")
    // Forty pieces 0.1 seconds apart outlast a request timeout of three seconds.
    let (slow, _) = try! await ephemeral { $0.timeoutIntervalForRequest = 3 }.data(from: at("/dribble"))
    check(slow == Data(String(repeating: "a", count: 40).utf8), "data rearms the request timeout")
    check(await limited(1, ephemeral { $0.timeoutIntervalForResource = 1 }, request("/endless")) == -1001,
          "resource timeout")

    // A load whose end is handled after the resource limit fails, also when it is handled before
    // the limit's timer. Without a delegate queue a completion handler runs on the session's own
    // queue, so a load that ends at once can hold that queue. The answer comes after 1 s, behind a
    // hold until 3 s, and a second hold, queued at 2 s, lasts until 6 s: the queue takes the answer
    // between the two, and its end, one step later, stands behind the second and ahead of the
    // timer's, which comes at 4 s.
    let late = ephemeral { $0.timeoutIntervalForResource = 4 }
    let ended = DispatchSemaphore(value: 0)
    let outcome = Log()
    let hold: @Sendable () -> Void = {
        late.dataTask(with: URL(string: "nashi-other://held/")!) { _, _, _ in usleep(3_000_000) }.resume()
    }
    late.dataTask(with: at("/held")) { _, _, error in
        outcome.add("\((error as? URLError)?.code.rawValue ?? 0)")
        ended.signal()
    }.resume()
    hold()
    usleep(2_000_000)
    hold()
    ended.wait()
    check(outcome.all == ["-1001"], "an end handled after the resource limit \(outcome.all)")
}
func status(_ response: URLResponse) -> Int { (response as! HTTPURLResponse).statusCode }
func ephemeral(_ change: (URLSessionConfiguration) -> Void = { _ in }) -> URLSession {
    let configuration = URLSessionConfiguration.ephemeral
    change(configuration)
    return URLSession(configuration: configuration)
}

switch mode {
case "stub":
    // Without the option no request leaves: the failure of a run with no network.
    check(await fetchCode(.shared, request("/echo")) == -1002, "stub")

case "requests":
    let session = ephemeral {
        $0.httpAdditionalHeaders = ["X-Session": "session", "X-Both": "session"]
    }
    var get = request("/echo?q=%E3%81%82")
    get.setValue("request", forHTTPHeaderField: "X-Both")
    get.setValue("", forHTTPHeaderField: "X-Empty")
    let (data, response) = try await session.data(for: get)
    var seen = echo(data)
    check(status(response) == 200 && response.url == get.url, "status and url")
    check(response.mimeType == "application/json" && response.expectedContentLength == Int64(data.count), "length")
    check((response as! HTTPURLResponse).value(forHTTPHeaderField: "X-Twice") == "one, two", "joined fields")
    check(seen.method == "GET" && seen.path == "/echo?q=%E3%81%82", "request line")
    check(seen.headers["x-session"] == "session" && seen.headers["x-both"] == "request", "headers")
    check(seen.headers["x-empty"] == "" && seen.body == "", "empty header and body")

    for method in ["POST", "PUT", "PATCH", "DELETE"] {
        let (data, _) = try await session.data(for: request("/echo", method, body: Data("body of \(method)".utf8)))
        seen = echo(data)
        check(seen.method == method && seen.body == "body of \(method)", method)
    }
    let (bare, _) = try await session.data(for: request("/echo", "POST"))
    check(echo(bare).headers["content-length"] == "0", "empty post")
    let (head, headResponse) = try await session.data(for: request("/echo", "HEAD"))
    check(head.isEmpty && status(headResponse) == 200, "head")

    let large = Data((0..<3_000_000).map { UInt8($0 % 251) })
    let (uploaded, _) = try await session.upload(for: request("/length", "POST"), from: large)
    check(String(decoding: uploaded, as: UTF8.self) == "\(large.count) \(large.reduce(0) { $0 + Int($1) })", "upload data")
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try large.write(to: file)
    let (fromFile, _) = try await session.upload(for: request("/length", "PUT"), fromFile: file)
    check(fromFile == uploaded, "upload file")
    try FileManager.default.removeItem(at: file)

    let (place, placed) = try await session.download(from: at("/bytes/100000"))
    let placedBytes = try Data(contentsOf: place)
    check(status(placed) == 200 && placedBytes.count == 100_000, "download")
    let (zipped, _) = try await session.data(from: at("/gzip"))
    check(zipped == Data(String(repeating: "squeezed ", count: 200).utf8), "gzip")
    let (missing, notFound) = try await session.data(from: at("/status/404"))
    check(status(notFound) == 404 && missing == Data("status 404".utf8), "404 is a response")
    let (_, bearer) = try await session.data(from: at("/status/401"))
    check(status(bearer) == 401, "401 without a challenge scheme")

    let caching = ephemeral()
    var cached = request("/echo?cache")
    cached.cachePolicy = .returnCacheDataDontLoad
    check(await fetchCode(caching, cached) == -1008, "nothing cached")
    cached.cachePolicy = .returnCacheDataElseLoad
    let (stored, _) = try await caching.data(for: cached)
    cached.cachePolicy = .returnCacheDataDontLoad
    let (again, _) = try await caching.data(for: cached)
    check(again == stored, "answered from the cache")

    var unbounded = request("/echo")
    unbounded.timeoutInterval = .infinity
    check(await fetchCode(ephemeral { $0.timeoutIntervalForResource = .infinity }, unbounded) == 0, "no time limit")
    // An answer of the app's own comes before the server's.
    let injected = ephemeral { $0.protocolClasses = [Injected.self] }
    let (_, own) = try await injected.data(from: at("/injected"))
    check(status(own) == 299, "protocol first")
    let (_, server) = try await injected.data(from: at("/echo"))
    check(status(server) == 200, "unclaimed by the protocol")

case "delegates":
    let recorder = Recorder()
    let session = URLSession(configuration: .ephemeral, delegate: recorder, delegateQueue: nil)
    var task: URLSessionTask = session.dataTask(with: request("/echo", "POST", body: Data("delegated".utf8)))
    task.resume()
    recorder.wait()
    check(recorder.log.all == ["sent 9", "response 200", "data", "complete 0"], "order \(recorder.log.all)")
    check(task.state == .completed && task.countOfBytesSent == 9 && task.countOfBytesExpectedToSend == 9, "counts")
    check(task.countOfBytesReceived == Int64(recorder.body.count) && echo(recorder.body).body == "delegated", "body")

    let upload = Recorder()
    let uploading = URLSession(configuration: .ephemeral, delegate: upload, delegateQueue: OperationQueue())
    uploading.uploadTask(with: request("/length", "POST"), from: Data(count: 500_000)).resume()
    upload.wait()
    check(upload.log.all == ["sent 500000", "response 200", "data", "complete 0"], "upload order \(upload.log.all)")

    let stream = Recorder()
    URLSession(configuration: .ephemeral, delegate: stream, delegateQueue: nil)
        .uploadTask(withStreamedRequest: request("/echo", "POST")).resume()
    stream.wait()
    check(stream.log.all == ["response 200", "data", "complete 0"], "streamed order \(stream.log.all)")
    check(echo(stream.body).body == "streamed", "streamed body")

    let download = Recorder()
    let downloading = URLSession(configuration: .ephemeral, delegate: download, delegateQueue: nil)
    task = downloading.downloadTask(with: at("/bytes/70000"))
    task.resume()
    download.wait()
    check(download.log.all == ["file", "complete 0"] && download.body.count == 70_000, "download delegate")

    let answered = DispatchSemaphore(value: 0)
    ephemeral().dataTask(with: at("/echo")) { data, response, error in
        check(error == nil && status(response!) == 200 && echo(data!).method == "GET", "completion handler")
        answered.signal()
    }.resume()
    answered.wait()

case "redirects":
    let recorder = Recorder()
    let session = URLSession(configuration: .ephemeral, delegate: recorder, delegateQueue: nil)
    for (code, method, body) in [(301, "GET", ""), (302, "GET", ""), (303, "GET", ""), (307, "POST", "kept"),
                                 (308, "POST", "kept")] {
        var post = request("/redirect/\(code)", "POST", body: Data("kept".utf8))
        post.setValue("secret", forHTTPHeaderField: "Authorization")
        let (data, response) = try await session.data(for: post)
        let seen = echo(data)
        check(seen.method == method && seen.body == body && response.url?.path == "/echo", "redirect \(code)")
        check(seen.headers["authorization"] == "secret", "same origin keeps Authorization")
    }
    var away = request("/redirect/away")
    away.setValue("secret", forHTTPHeaderField: "Authorization")
    let (data, _) = try await session.data(for: away)
    check(echo(data).headers["authorization"] == nil, "another host gets no Authorization")
    let delegated = Recorder()
    let following = URLSession(configuration: .ephemeral, delegate: delegated, delegateQueue: nil)
    following.dataTask(with: at("/redirect/302")).resume()
    delegated.wait()
    check(delegated.log.all == ["redirect 302 /echo", "response 200", "data", "complete 0"], "\(delegated.log.all)")
    let refusing = Recorder()
    refusing.refuseRedirects = true
    let staying = URLSession(configuration: .ephemeral, delegate: refusing, delegateQueue: nil)
    staying.dataTask(with: at("/redirect/302")).resume()
    refusing.wait()
    check(refusing.log.all == ["redirect 302 /echo", "response 302", "data", "complete 0"], "\(refusing.log.all)")
    check(refusing.body == Data("moved".utf8), "the redirect's own body")
    check(await fetchCode(ephemeral(), request("/loop")) == -1007, "too many redirects")

    // The configuration's credentials stay at the origin they were given for.
    let configured = ephemeral {
        $0.httpAdditionalHeaders = ["authorization": "configured", "Cookie": "kept=1", "X-Session": "session"]
    }
    let (near, _) = try await configured.data(from: at("/redirect/302"))
    check(echo(near).headers["authorization"] == "configured" && echo(near).headers["cookie"] == "kept=1",
          "same origin keeps the configured fields")
    for path in ["/redirect/away", "/redirect/far"] {
        let (far, _) = try await configured.data(from: at(path))
        let fields = echo(far).headers
        check(fields["authorization"] == nil && fields["cookie"] == nil, "\(path) drops the configured credentials")
        check(fields["x-session"] == "session", "\(path) keeps the other fields")
    }

    // Each load of a redirected upload counts its own bytes.
    let length: Int64 = 3_000_000
    for (code, sends) in [(307, 2), (308, 2), (303, 1)] {
        let recorder = Recorder()
        let uploading = URLSession(configuration: .ephemeral, delegate: recorder, delegateQueue: nil)
        let task = uploading.uploadTask(with: request("/redirect/\(code)", "POST"), from: Data(count: Int(length)))
        task.resume()
        recorder.wait()
        check(recorder.log.all.last == "complete 0", "upload over \(code) \(recorder.log.all)")
        check(recorder.reports.allSatisfy { $0.bytes > 0 }, "bytes sent over \(code) \(recorder.reports)")
        check(recorder.reports.reduce(0) { $0 + $1.bytes } == length * Int64(sends), "sum over \(code)")
        check(recorder.reports.filter { $0.total == length }.count == sends, "totals over \(code)")
        let last = sends == 2 ? length : 0
        check(task.countOfBytesSent == last && task.countOfBytesExpectedToSend == last, "counts after \(code)")
    }

case "cookies":
    let session = ephemeral()
    _ = try await session.data(from: at("/cookies"))
    let (data, _) = try await session.data(from: at("/echo"))
    let sent = echo(data).headers["cookie"]?.components(separatedBy: "; ").sorted()
    check(sent == ["first=1", "second=2"], "cookies \(String(describing: sent))")
    check(session.configuration.httpCookieStorage?.cookies?.count == 2, "stored")
    var without = request("/echo")
    without.httpShouldHandleCookies = false
    let (plain, _) = try await session.data(for: without)
    check(echo(plain).headers["cookie"] == nil, "request without cookies")
    let never = ephemeral { $0.httpCookieAcceptPolicy = .never }
    _ = try await never.data(from: at("/cookies"))
    check(never.configuration.httpCookieStorage?.cookies?.isEmpty ?? true, "never accepted")

case "failures":
    let session = ephemeral()
    // arguments[2] is a port nothing listens on.
    check(await fetchCode(session, URLRequest(url: URL(string: "http://127.0.0.1:\(arguments[2])/")!)) == -1004, "refused")
    let long = String(repeating: "a", count: 64)
    check(await fetchCode(session, URLRequest(url: URL(string: "http://\(long).invalid/")!)) == -1003, "no host")
    // Nothing is sent for these, so a port nothing listens on still gives -1000.
    let nowhere = URL(string: "http://127.0.0.1:\(arguments[2])/")!
    var zero = URLRequest(url: nowhere)
    zero.setValue("one\0two", forHTTPHeaderField: "X-Broken")
    check(zero.value(forHTTPHeaderField: "X-Broken") != nil, "the zero byte is in the request")
    check(await fetchCode(session, zero) == -1000, "zero byte in a value")
    var named = URLRequest(url: nowhere)
    named.setValue("value", forHTTPHeaderField: "X Broken")
    check(named.value(forHTTPHeaderField: "X Broken") != nil, "the name is in the request")
    check(await fetchCode(session, named) == -1000, "header name that is no token")
    var method = URLRequest(url: nowhere)
    method.httpMethod = "GE T"
    check(await fetchCode(session, method) == -1000, "method that is no token")

    check(await fetchCode(session, request("/drop")) == -1005, "closed unanswered")
    check(await fetchCode(session, request("/half")) == -1005, "closed midway")
    check(await fetchCode(session, request("/garbage")) == -1017, "not HTTP")
    check(await fetchCode(session, URLRequest(url: URL(string: "nashi-other://127.0.0.1/")!)) == -1002, "scheme")

    await checkLimits()

    let pending = Task { await fetchCode(session, request("/stall")) }
    try await Task.sleep(nanoseconds: 300_000_000)
    pending.cancel()
    check(await pending.value == -999, "cancelled async load")
    let recorder = Recorder()
    let cancelling = URLSession(configuration: .ephemeral, delegate: recorder, delegateQueue: nil)
    let task = cancelling.dataTask(with: at("/half-wait"))
    task.resume()
    while recorder.log.all.isEmpty { usleep(20_000) }
    task.cancel()
    recorder.wait()
    check(recorder.log.all.last == "complete -999", "cancelled midway \(recorder.log.all)")

case "background":
    let configuration = URLSessionConfiguration.background(withIdentifier: "test")
    let background = URLSession(configuration: configuration, delegate: Recorder(), delegateQueue: nil)
    // An injected response still answers.
    let injected = Recorder()
    let answered = URLSession(configuration: configuration, delegate: injected, delegateQueue: nil)
    answered.dataTask(with: at("/injected")).resume()
    injected.wait()
    check(injected.log.all.last == "complete 0", "injected \(injected.log.all)")
    say("injected")
    background.dataTask(with: at("/echo")).resume()
    try await Task.sleep(nanoseconds: 30_000_000_000)
    preconditionFailure("a background load was sent")

case "zero-timeout":
    var immediate = request("/echo")
    immediate.timeoutInterval = 0
    _ = await fetchCode(ephemeral(), immediate)
    preconditionFailure("a timeout of zero was taken")

case "tls":
    // arguments: the trusted server, then one address and expected code for each other server.
    let session = ephemeral()
    var index = 2
    while index < arguments.count {
        let code = await fetchCode(session, URLRequest(url: URL(string: arguments[index])!))
        check(code == Int(arguments[index + 1])!, "\(arguments[index]) gave \(code)")
        index += 2
    }
    let (data, response) = try await session.data(from: at("/echo"))
    check(status(response) == 200 && echo(data).method == "GET", "trusted")
    for (disposition, expected) in [(URLSession.AuthChallengeDisposition.performDefaultHandling, 0),
                                    (.cancelAuthenticationChallenge, -999)] {
        let trust = Trust(disposition)
        let asked = URLSession(configuration: .ephemeral, delegate: trust, delegateQueue: nil)
        check(await fetchCode(asked, request("/echo")) == expected, "after the challenge \(expected)")
        check(trust.log.all == [NSURLAuthenticationMethodServerTrust], "asked \(trust.log.all)")
    }

case "connectivity":
    let transport = try SessionTransport(response: { _ in .failure("not a UI app") })!
    Thread { while true { _ = try? transport.serveNextRequest(timeoutMilliseconds: -1) } }.start()
    let session = ephemeral()
    let recorder = Recorder()
    let interrupted = URLSession(configuration: .ephemeral, delegate: recorder, delegateQueue: nil)
    interrupted.dataTask(with: at("/half-wait")).resume()
    while recorder.log.all.isEmpty { usleep(20_000) }
    say("loading")
    recorder.wait()
    check(recorder.log.all.last == "complete -1005", "lost midway \(recorder.log.all)")
    check(await fetchCode(session, request("/echo")) == -1009, "offline")
    let brief = ephemeral { $0.waitsForConnectivity = true; $0.timeoutIntervalForResource = 0.5 }
    check(await fetchCode(brief, request("/echo")) == -1001, "resource timeout while waiting")
    let waiter = Recorder()
    let configuration = URLSessionConfiguration.ephemeral
    configuration.waitsForConnectivity = true
    let waiting = URLSession(configuration: configuration, delegate: waiter, delegateQueue: nil)
    waiting.dataTask(with: at("/echo")).resume()
    waiter.wait()
    check(waiter.log.all == ["response 200", "data", "complete 0"], "after the wait \(waiter.log.all)")

case "limits":
    await checkLimits()

case "advance":
    let transport = try SessionTransport(response: { _ in .failure("not a UI app") })!
    transport.drivesClock = true
    Thread { while true { _ = try? transport.serveNextRequest(timeoutMilliseconds: -1) } }.start()
    let recorder = Recorder()
    let start = Date()
    let configuration = URLSessionConfiguration.ephemeral
    configuration.timeoutIntervalForResource = 1800
    URLSession(configuration: configuration, delegate: recorder, delegateQueue: nil).dataTask(with: at("/gate")).resume()
    while !recorder.log.all.contains("data") { usleep(20_000) }
    say("loading")
    // The main queue, which moves the clock, stays free.
    await Task.detached { recorder.wait() }.value
    check(Date().timeIntervalSince(start) >= 3600, "the clock was advanced")
    check(recorder.log.all == ["response 200", "data", "complete 0"], "under way \(recorder.log.all)")
    check(recorder.body.count == 2000, "the whole body")

case "fixtures":
    let (data, response) = try await URLSession.shared.data(from: at("/injected"))
    check(status(response) == 201 && data == Data("fixture".utf8), "fixture first")
    let (echoed, _) = try await URLSession.shared.data(from: at("/echo"))
    check(echo(echoed).method == "GET", "no fixture goes to the server")

default:
    preconditionFailure("unknown mode \(mode)")
}
say("\(mode) verified")
